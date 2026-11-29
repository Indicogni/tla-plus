#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Cross-checks the Scheduler Game's fair components (site/assets/labs/scheduler.js)
// against TLC liveness runs on the pinned jar (AUTHORING.md §7.11, ENABLED rule).
//
// For every scheduler model in labs/data/scheduler/ and every setting of the
// lab's fairness switches (Next: none or WF; each action family: none, WF or
// SF), and for every action the scheduler may refuse (none, or one label), the
// lab computes its fair components. A wrapper module extends the model's own
// module with a spec that has exactly that fairness, and TLC checks:
//
//   Stays      []<><<R>>_vars \/ <>[](state in some fair component)   must pass:
//              every allowed behavior that takes the refused action R only
//              finitely often visits no other state infinitely often;
//   NotStuck_k ~(<>[][~R]_vars /\ <>[](in component k) /\ []<>s for each s in it)
//              must be violated: some allowed behavior stops taking R, stays in
//              component k and visits all of it.
//
// One mutant per model (a fair component with one state removed) must be
// refuted, so the check can fail.
//
//   TLA_JAVA=/path/to/java node site/test-fixtures/regen-scheduler.mjs [--check]
//
// Writes site/test-fixtures/scheduler/<key with / as __>.json; with --check,
// compares instead. site/test/scheduler.test.mjs reads these files without Java.

import { spawn } from 'node:child_process';
import { readFileSync, writeFileSync, mkdirSync, rmSync, mkdtempSync, existsSync, readdirSync, statSync, cpSync } from 'node:fs';
import { join, dirname, resolve, basename } from 'node:path';
import { tmpdir } from 'node:os';
import { fileURLToPath } from 'node:url';
import { createHash } from 'node:crypto';
import { NEXT, actionFamilies, actionLabels, familyOf, fairComponents } from '../assets/labs/scheduler.js';
import { cfgOfKey } from '../lib/labgen.mjs';
import { parseValue } from '../lib/tla-value.mjs';

const HERE = dirname(fileURLToPath(import.meta.url));
const REPO = resolve(HERE, '..', '..');
const OUT = join(HERE, 'scheduler');
const JAR = process.env.TLA_JAR || join(REPO, '.tools', 'tla2tools.jar');
const JAVA = process.env.TLA_JAVA || 'java';
const CHECK = process.argv.includes('--check');
const POOL = Number(process.env.XCHECK_JOBS || 6);

/** Every switch setting the lab offers for these families. */
export function combos(fams) {
  let out = [{}];
  for (const f of [NEXT, ...fams.filter((x) => x !== NEXT)]) {
    const opts = f === NEXT ? ['', 'WF'] : ['', 'WF', 'SF'];
    out = out.flatMap((c) => opts.map((o) => (o ? { ...c, [f]: o } : { ...c })));
  }
  return out;
}

const walk = (d) => readdirSync(d).flatMap((e) => (statSync(join(d, e)).isDirectory() ? walk(join(d, e)) : [join(d, e)]));

/** TLA+ text for a lab JSON value; model values become constants LabMV_<name>. */
function toTla(v, mvs) {
  if (typeof v === 'boolean') return v ? 'TRUE' : 'FALSE';
  if (typeof v === 'number') return String(v);
  if (typeof v === 'string') return JSON.stringify(v);
  if (v && 'mv' in v) { mvs.add(v.mv); return `LabMV_${v.mv}`; }
  if (v.set) return `{${v.set.map((x) => toTla(x, mvs)).join(', ')}}`;
  if (v.seq) return `<<${v.seq.map((x) => toTla(x, mvs)).join(', ')}>>`;
  if (v.rec) return `[${Object.entries(v.rec).map(([k, x]) => `${k} |-> ${toTla(x, mvs)}`).join(', ')}]`;
  if (v.fn) return v.fn.length ? `(${v.fn.map(([k, x]) => `${toTla(k, mvs)} :> ${toTla(x, mvs)}`).join(' @@ ')})` : '<<>>';
  throw new Error(`cannot write ${JSON.stringify(v)} as TLA+`);
}

/** "Acquire(A)" -> "Acquire(LabMV_A)". */
function actionTla(label, mvs) {
  const m = /^([^(]+)(?:\((.*)\))?$/.exec(label.trim());
  if (!m[2]) return m[1];
  const args = parseValue(`<<${m[2]}>>`).seq;
  return `${m[1]}(${args.map((a) => toTla(a, mvs)).join(', ')})`;
}

/** Keep only the CONSTANT(S) sections of a cfg. */
function constantsOf(cfgText) {
  const keep = [];
  let on = false;
  for (const raw of cfgText.split('\n')) {
    const line = raw.replace(/\\\*.*$/, '');
    const kw = /^\s*([A-Z_]+)\b/.exec(line);
    if (kw && /^(CONSTANTS?|SPECIFICATION|INIT|NEXT|INVARIANTS?|PROPERT(Y|IES)|CHECK_DEADLOCK|ALIAS|CONSTRAINTS?|ACTION_CONSTRAINTS?|SYMMETRY|VIEW|POSTCONDITION)$/.test(kw[1])) on = /^CONSTANTS?$/.test(kw[1]);
    if (on && line.trim()) keep.push(line);
  }
  return keep.join('\n');
}

function wrapper(module, data, fairness, comps, refuse = null) {
  const mvs = new Set();
  const fair = [];
  const labels = actionLabels(data);
  if (fairness[NEXT]) fair.push(`${fairness[NEXT]}_vars(Next)`);
  for (const f of actionFamilies(data)) if (f !== NEXT && fairness[f]) for (const l of labels.filter((x) => familyOf(x) === f)) fair.push(`${fairness[f]}_vars(${actionTla(l, mvs)})`);
  const st = data.states.map((s) => `LabS_${s.id} == ${data.vars.map((v) => `(${v} = ${toTla(s.v[v], mvs)})`).join(' /\\ ')}`);
  const inSet = (ids) => (ids.length ? ids.map((id) => `LabS_${id}`).join(' \\/ ') : 'FALSE');
  const r = refuse ? actionTla(refuse, mvs) : null;
  const props = [`LabStays == ${r ? `[]<><<${r}>>_vars \\/ ` : ''}<>[](${inSet(comps.flat())})`,
    ...comps.map((c, k) => `LabNotStuck_${k} == ~(${r ? `<>[][~${r}]_vars /\\ ` : ''}<>[](${inSet(c)}) /\\ ${c.map((id) => `[]<>LabS_${id}`).join(' /\\ ')})`)];
  return `---- MODULE MCLabFair ----
EXTENDS ${module}, TLC
${mvs.size ? `CONSTANTS ${[...mvs].map((m) => `LabMV_${m}`).join(', ')}` : ''}
LabSpec == Init /\\ [][Next]_vars${fair.map((f) => ` /\\ ${f}`).join('')}
${st.join('\n')}
${props.join('\n')}
====
\\* model values: ${[...mvs].join(' ')}
`;
}

let runId = 0;
function tlc(dir, prop, mvs, constants) {
  return new Promise((done, fail) => {
    const id = runId++;
    const cfg = `MCLabFair_${id}.cfg`;
    writeFileSync(join(dir, cfg), `${constants}\n${mvs.length ? `CONSTANTS\n${mvs.map((m) => `    LabMV_${m} = ${m}`).join('\n')}\n` : ''}SPECIFICATION LabSpec\nPROPERTY ${prop}\n`);
    const p = spawn(JAVA, ['-XX:+UseParallelGC', '-XX:ParallelGCThreads=1', '-Xmx512m', '-cp', JAR, 'tlc2.TLC', '-workers', '1', '-fp', '7', '-seed', '1',
      '-noGenerateSpecTE', '-cleanup', '-metadir', join(dir, `states-${id}`), '-config', cfg, 'MCLabFair'], { cwd: dir });
    let log = '';
    p.stdout.on('data', (b) => { log += b; });
    p.stderr.on('data', (b) => { log += b; });
    p.on('close', () => {
      if (/Model checking completed\. No error has been found\./.test(log)) done('pass');
      else if (/Temporal propert(y|ies) .*violated|is violated/.test(log)) done('violated');
      else fail(new Error(`TLC gave no verdict for ${prop}:\n${log.slice(-3000)}`));
    });
  });
}

async function pool(tasks) {
  const out = new Array(tasks.length);
  let next = 0;
  await Promise.all(Array.from({ length: POOL }, async () => { while (next < tasks.length) { const k = next++; out[k] = await tasks[k](); } }));
  return out;
}

const jarHash = createHash('sha256').update(readFileSync(JAR)).digest('hex').slice(0, 8);
const files = existsSync(join(REPO, 'labs', 'data', 'scheduler')) ? walk(join(REPO, 'labs', 'data', 'scheduler')).filter((f) => f.endsWith('.json')) : [];
const bases = files.map((f) => JSON.parse(readFileSync(f, 'utf8'))).filter((d) => (d.variant || 'base') === 'base');
let failed = false;
const work = mkdtempSync(join(tmpdir(), 'scheduler-xcheck-'));
try {
  for (const data of bases) {
    const cfgPath = join(REPO, cfgOfKey(data.key));
    const module = basename(cfgPath).split('.')[0];
    const constants = constantsOf(readFileSync(cfgPath, 'utf8'));
    const all = combos(actionFamilies(data)).flatMap((fairness) => [null, ...actionLabels(data)].map((refuse) => ({ fairness, refuse })));
    const tasks = [];
    const plan = all.map(({ fairness, refuse }, ci) => {
      const comps = fairComponents(data, fairness, refuse);
      const dir = join(work, `${ci}`);
      cpSync(dirname(cfgPath), dir, { recursive: true, filter: (s) => !/\/(output|\.tla-out)$/.test(s) });
      const text = wrapper(module, data, fairness, comps, refuse);
      writeFileSync(join(dir, 'MCLabFair.tla'), text);
      const mvs = (/\\\* model values: (.*)$/m.exec(text)?.[1] || '').split(' ').filter(Boolean);
      const entry = { fairness, refuse, components: comps, tlc: { stays: null, components: [] } };
      tasks.push(async () => { entry.tlc.stays = await tlc(dir, 'LabStays', mvs, constants); });
      comps.forEach((c, k) => tasks.push(async () => { entry.tlc.components[k] = await tlc(dir, `LabNotStuck_${k}`, mvs, constants); }));
      return entry;
    });
    // Mutant: drop the last state of the largest fair component under no fairness.
    const none = fairComponents(data, {});
    const big = none.reduce((a, c) => (c.length > a.length ? c : a), []);
    let mutant = 'skipped';
    if (big.length > 1) {
      const dir = join(work, 'mutant');
      cpSync(dirname(cfgPath), dir, { recursive: true, filter: (s) => !/\/(output|\.tla-out)$/.test(s) });
      const cut = none.map((c) => (c === big ? c.slice(0, -1) : c));
      const text = wrapper(module, data, {}, cut);
      writeFileSync(join(dir, 'MCLabFair.tla'), text);
      const mvs = (/\\\* model values: (.*)$/m.exec(text)?.[1] || '').split(' ').filter(Boolean);
      tasks.push(async () => { mutant = (await tlc(dir, 'LabStays', mvs, constants)) === 'violated' ? 'caught' : 'missed'; });
    }
    await pool(tasks);
    const bad = plan.filter((e) => e.tlc.stays !== 'pass' || e.tlc.components.some((v) => v !== 'violated'));
    for (const e of bad) console.log(`DIFF ${data.key} ${JSON.stringify(e.fairness)} refuse ${e.refuse}: ${JSON.stringify(e.components)} TLC ${JSON.stringify(e.tlc)}`);
    console.log(`${bad.length ? 'DIFF' : 'ok  '} ${data.key}: ${plan.length} settings (fairness x refused action), ${tasks.length} TLC runs; mutant ${mutant}`);
    if (bad.length || mutant !== 'caught') failed = true;
    const doc = {
      note: 'Written by site/test-fixtures/regen-scheduler.mjs from TLC runs on the pinned jar. Do not edit by hand.',
      key: data.key, jar: jarHash, families: actionFamilies(data), mutant,
      combos: plan,
    };
    const text = JSON.stringify(doc, null, 1).replace(/\[\s+([^\[\]{}]*?)\s+\]/g, (m, inner) => `[${inner.replace(/\s+/g, ' ')}]`) + '\n';
    const out = join(OUT, `${data.key.split('/').join('__')}.json`);
    if (CHECK) {
      const same = existsSync(out) && readFileSync(out, 'utf8') === text;
      console.log(same ? `fresh ${out.slice(REPO.length + 1)}` : `STALE ${out.slice(REPO.length + 1)}`);
      if (!same) failed = true;
    } else {
      mkdirSync(OUT, { recursive: true });
      writeFileSync(out, text);
      console.log(`wrote ${out.slice(REPO.length + 1)}`);
    }
  }
} finally {
  rmSync(work, { recursive: true, force: true });
}
if (failed) { console.error('scheduler cross-check: failed'); process.exitCode = 1; }
