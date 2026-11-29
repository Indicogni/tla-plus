#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Cross-checks the Lasso Lab's evaluator (site/assets/labs/lasso.js) against
// TLC on the pinned jar (AUTHORING.md §7.11, Tier B item 2).
//
//  1. Each fixture lasso becomes a TLA+ spec whose only non-stuttering behavior
//     is that lasso: one variable i, a deterministic Next along the lasso and
//     WF_vars(Next). Every operator row is checked with TLC as a PROPERTY, one
//     run per row, and TLC's verdict is recorded.
//  2. Every lasso of up to MAX states, with every painting of P and Q, is put
//     into one spec (a variable f picks the lasso in the initial state). For
//     each row, TLC checks the property "f is a lasso where the evaluator says
//     the row holds, and the row holds; or f is one where the evaluator says it
//     fails, and it fails". A pass means TLC agrees with the evaluator on all
//     of them.
//
//   TLA_JAVA=/path/to/java node site/test-fixtures/regen-lasso.mjs [--check]
//
// Writes site/test-fixtures/lasso/tlc-verdicts.json; with --check, compares
// instead and exits 1 on any difference. site/test/lasso.test.mjs reads the
// file without Java.

import { spawnSync } from 'node:child_process';
import { readFileSync, writeFileSync, mkdirSync, rmSync, mkdtempSync, existsSync } from 'node:fs';
import { join, dirname, resolve } from 'node:path';
import { tmpdir } from 'node:os';
import { fileURLToPath } from 'node:url';
import { createHash } from 'node:crypto';
import { OPS, FIXTURES, evaluate } from '../assets/labs/lasso.js';

const HERE = dirname(fileURLToPath(import.meta.url));
const REPO = resolve(HERE, '..', '..');
const OUT = join(HERE, 'lasso', 'tlc-verdicts.json');
const JAR = process.env.TLA_JAR || join(REPO, '.tools', 'tla2tools.jar');
const JAVA = process.env.TLA_JAVA || 'java';
const MAX = 4;
const CHECK = process.argv.includes('--check');

const FORMULA = { now: 'P', always: '[]P', eventually: '<>P', inf: '[]<>P', stable: '<>[]P', leads: 'P ~> Q' };
for (const o of OPS) if (!FORMULA[o.id]) throw new Error(`no TLA+ formula for row ${o.id}`);

const work = mkdtempSync(join(tmpdir(), 'lasso-xcheck-'));
let runs = 0;

/** Run TLC; return 'pass', 'violated', or throw with the log. */
function tlc(module, text, cfg) {
  const dir = join(work, `${module}-${runs++}`);
  mkdirSync(dir, { recursive: true });
  writeFileSync(join(dir, `${module}.tla`), text);
  writeFileSync(join(dir, `${module}.cfg`), cfg);
  const r = spawnSync(JAVA, ['-XX:+UseParallelGC', '-XX:ParallelGCThreads=1', '-Xmx1g', '-cp', JAR, 'tlc2.TLC', '-workers', '1', '-fp', '7', '-seed', '1',
    '-noGenerateSpecTE', '-cleanup', '-metadir', join(dir, 'states'), '-config', `${module}.cfg`, module], { cwd: dir, encoding: 'utf8', timeout: 600000 });
  const log = (r.stdout || '') + (r.stderr || '');
  if (/Model checking completed\. No error has been found\./.test(log)) return 'pass';
  if (/Temporal propert(y|ies) \S* ?(was|were) violated|is violated|was violated/.test(log)) return 'violated';
  throw new Error(`TLC gave no verdict for ${module}:\n${log.slice(-3000)}`);
}

const set = (arr) => `{${arr.map((x, i) => (x ? i : null)).filter((x) => x !== null).join(', ')}}`;

function fixtureSpec(fx, op) {
  const n = fx.p.length;
  return `---- MODULE LassoFixture ----
EXTENDS Naturals
VARIABLE i
vars == << i >>
Init == i = 0
Next == i' = IF i = ${n - 1} THEN ${fx.loop} ELSE i + 1
Spec == Init /\\ [][Next]_vars /\\ WF_vars(Next)
P == i \\in ${set(fx.p)}
Q == i \\in ${set(fx.q)}
Row == ${FORMULA[op]}
====
`;
}

function* allLassos(max) {
  for (let n = 1; n <= max; n++) {
    for (let loop = 0; loop < n; loop++) {
      for (let bits = 0; bits < 1 << (2 * n); bits++) {
        const p = [], q = [];
        for (let i = 0; i < n; i++) { p.push(!!(bits & (1 << i))); q.push(!!(bits & (1 << (n + i)))); }
        yield { p, q, loop };
      }
    }
  }
}

function sweepSpec(lassos, op, holds) {
  const tup = (xs) => `<< ${xs.join(', ')} >>`;
  const yes = lassos.map((l, k) => (holds[k] ? k + 1 : null)).filter((x) => x !== null);
  return `---- MODULE LassoSweep ----
EXTENDS Naturals
VARIABLES f, i
vars == << f, i >>
Len == ${tup(lassos.map((l) => l.p.length))}
LoopAt == ${tup(lassos.map((l) => l.loop))}
PS == ${tup(lassos.map((l) => set(l.p)))}
QS == ${tup(lassos.map((l) => set(l.q)))}
Init == f \\in 1..${lassos.length} /\\ i = 0
Next == /\\ i' = IF i = Len[f] - 1 THEN LoopAt[f] ELSE i + 1
        /\\ UNCHANGED f
Spec == Init /\\ [][Next]_vars /\\ WF_vars(Next)
P == i \\in PS[f]
Q == i \\in QS[f]
Holds == {${yes.join(', ')}}
Row == \\/ (f \\in Holds /\\ (${FORMULA[op]}))
       \\/ (f \\notin Holds /\\ ~(${FORMULA[op]}))
====
`;
}

const cfg = 'SPECIFICATION Spec\nPROPERTY Row\n';

try {
  const jarHash = createHash('sha256').update(readFileSync(JAR)).digest('hex').slice(0, 8);
  const fixtures = FIXTURES.map((fx) => {
    const ev = evaluate(fx);
    const verdicts = {};
    for (const o of OPS) {
      verdicts[o.id] = tlc('LassoFixture', fixtureSpec(fx, o.id), cfg) === 'pass';
      const agree = verdicts[o.id] === ev[o.id].holds;
      console.log(`${agree ? 'ok  ' : 'DIFF'} ${fx.id} ${FORMULA[o.id]}: TLC ${verdicts[o.id] ? 'holds' : 'violated'}, evaluator ${ev[o.id].holds ? 'holds' : 'fails'}`);
    }
    return { id: fx.id, p: fx.p, q: fx.q, loop: fx.loop, tlc: verdicts };
  });
  const lassos = [...allLassos(MAX)];
  const evs = lassos.map((l) => evaluate(l));
  const rows = {};
  for (const o of OPS) {
    rows[o.id] = tlc('LassoSweep', sweepSpec(lassos, o.id, evs.map((e) => e[o.id].holds)), cfg);
    console.log(`${rows[o.id] === 'pass' ? 'ok  ' : 'DIFF'} sweep ${FORMULA[o.id]} over ${lassos.length} lassos: ${rows[o.id]}`);
  }
  // The sweep must be able to fail: flip the evaluator's answer for one lasso
  // (the last one, a four-state lasso) and TLC has to refute the row.
  const mutants = {};
  for (const o of OPS) {
    const flipped = evs.map((e, k) => (k === lassos.length - 1 ? !e[o.id].holds : e[o.id].holds));
    mutants[o.id] = tlc('LassoSweep', sweepSpec(lassos, o.id, flipped), cfg) === 'violated' ? 'caught' : 'missed';
    console.log(`${mutants[o.id] === 'caught' ? 'ok  ' : 'DIFF'} sweep ${FORMULA[o.id]} with one answer flipped: ${mutants[o.id]}`);
  }
  const doc = {
    note: 'Written by site/test-fixtures/regen-lasso.mjs from TLC runs on the pinned jar. Do not edit by hand.',
    jar: jarHash,
    formulas: FORMULA,
    fixtures,
    sweep: { maxStates: MAX, lassos: lassos.length, rows, flippedAnswer: mutants },
  };
  // One line per array of booleans keeps the file readable.
  const text = JSON.stringify(doc, null, 1).replace(/\[\s+((?:true|false)(?:,\s+(?:true|false))*)\s+\]/g, (m, inner) => `[${inner.replace(/\s+/g, ' ')}]`) + '\n';
  if (CHECK) {
    const same = existsSync(OUT) && readFileSync(OUT, 'utf8') === text;
    console.log(same ? 'lasso cross-check: fresh' : 'lasso cross-check: STALE (run without --check)');
    process.exitCode = same ? 0 : 1;
  } else {
    mkdirSync(dirname(OUT), { recursive: true });
    writeFileSync(OUT, text);
    console.log(`wrote ${OUT.slice(REPO.length + 1)} (${runs} TLC runs)`);
  }
  const bad = fixtures.some((fx) => OPS.some((o) => fx.tlc[o.id] !== evaluate(fx)[o.id].holds)) || Object.values(rows).some((r) => r !== 'pass') || Object.values(mutants).some((r) => r !== 'caught');
  if (bad) { console.error('lasso cross-check: TLC and the evaluator disagree'); process.exitCode = 1; }
} finally {
  rmSync(work, { recursive: true, force: true });
}
