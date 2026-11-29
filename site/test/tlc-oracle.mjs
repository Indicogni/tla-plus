// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// TLC and SANY as oracles for the state-graph builder's Tier B core
// (AUTHORING.md §7.11: the course's builder models must match their TLA+
// twins in TLC's dump, and the evaluator must mean what TLA+ means).
// Used by site/test/state-graph.test.mjs. Needs Java and the pinned jar; when
// they are missing, java() returns null and the tests that need it say so.
//
//   node site/test/tlc-oracle.mjs --write   rewrite site/test/golden/state-graph/*.json
//                                           from TLC runs of every model's twin

import { spawnSync } from 'node:child_process';
import { mkdtempSync, rmSync, readFileSync, writeFileSync, readdirSync, copyFileSync, existsSync, mkdirSync } from 'node:fs';
import { join, dirname, basename } from 'node:path';
import { tmpdir } from 'node:os';
import { fileURLToPath } from 'node:url';
import { convert, cfgOfKey } from '../lib/labgen.mjs';

export const REPO = join(dirname(fileURLToPath(import.meta.url)), '..', '..');
export const JAR = join(REPO, '.tools', 'tla2tools.jar');
export const MODELS = join(REPO, 'labs', 'models', 'state-graph');
export const GOLDEN = join(REPO, 'site', 'test', 'golden', 'state-graph');

let javaBin;
/** The Java binary, or null when Java or the jar is missing. */
export function java() {
  if (javaBin !== undefined) return javaBin;
  javaBin = null;
  if (!existsSync(JAR)) return null;
  for (const bin of [process.env.TLA_JAVA, join(REPO, '.tools', 'jdk', 'bin', 'java'), 'java'].filter(Boolean)) {
    const r = spawnSync(bin, ['-version'], { encoding: 'utf8' });
    if (r.status === 0) { javaBin = bin; break; }
  }
  return javaBin;
}

function run(args, cwd) {
  return spawnSync(java(), ['-Xmx512m', '-XX:+UseSerialGC', '-cp', JAR, ...args], { cwd, encoding: 'utf8', timeout: 120000 });
}

/** Every builder model file, parsed. */
export function models() {
  return readdirSync(MODELS).filter((f) => f.endsWith('.json')).sort().map((f) => ({ file: f, model: JSON.parse(readFileSync(join(MODELS, f), 'utf8')) }));
}

/**
 * TLC's full reachable graph of a twin, as lab data. The cfg keeps its
 * behaviour spec and constants; invariants, properties and deadlock checking
 * are dropped so that TLC explores everything (a twin may deadlock on purpose).
 */
export function tlcGraph(twinKey) {
  const cfgRel = cfgOfKey(twinKey);
  const cfgPath = join(REPO, cfgRel);
  const dir = dirname(cfgPath);
  const module = basename(cfgPath).split('.')[0];
  const work = mkdtempSync(join(tmpdir(), 'sg-twin-'));
  try {
    for (const f of readdirSync(dir)) if (f.endsWith('.tla')) copyFileSync(join(dir, f), join(work, f));
    const keep = readFileSync(cfgPath, 'utf8').split('\n').filter((l) => !/^\s*(\\\*|INVARIANTS?\b|PROPERT(Y|IES)\b|ALIAS\b|CHECK_DEADLOCK\b|VIEW\b|CONSTRAINTS?\b|ACTION_CONSTRAINTS?\b|SYMMETRY\b)/.test(l));
    writeFileSync(join(work, 'Twin.cfg'), keep.join('\n') + '\n');
    const r = run(['tlc2.TLC', '-workers', '1', '-deadlock', '-cleanup', '-dump', 'dot,actionlabels', join(work, 'states'), '-config', 'Twin.cfg', module], work);
    const dot = [join(work, 'states.dot'), join(work, 'states.dot.dot')].find(existsSync);
    if (!dot) throw new Error(`TLC wrote no dump for ${twinKey}:\n${(r.stdout || '') + (r.stderr || '')}`);
    if (!/Model checking completed\. No error has been found/.test(r.stdout || '')) throw new Error(`TLC did not finish ${twinKey} cleanly:\n${r.stdout}`);
    const d = convert({ lab: 'state-graph', key: twinKey, variant: 'base', jar: 'golden', dot: readFileSync(dot, 'utf8') });
    return { key: twinKey, vars: d.vars, init: d.init, states: d.states, edges: d.edges };
  } finally { rmSync(work, { recursive: true, force: true }); }
}

/** Does SANY accept `X == <expr>` (with a, b, n, s defined)? */
export function sanyAccepts(expr) {
  const work = mkdtempSync(join(tmpdir(), 'sg-sany-'));
  try {
    writeFileSync(join(work, 'E.tla'), `---- MODULE E ----\nEXTENDS Integers\na == TRUE\nb == FALSE\nn == 7\ns == "x"\nX == ${expr}\n====\n`);
    const r = run(['tla2sany.SANY', 'E.tla'], work);
    const out = (r.stdout || '') + (r.stderr || '');
    return !/\*\*\* Errors|Could not parse|parse error|Fatal errors|Semantic errors/i.test(out) && r.status === 0;
  } finally { rmSync(work, { recursive: true, force: true }); }
}

/** Does SANY accept a whole module? */
export function sanyModule(name, text) {
  const work = mkdtempSync(join(tmpdir(), 'sg-sany-'));
  try {
    writeFileSync(join(work, `${name}.tla`), text);
    const r = run(['tla2sany.SANY', `${name}.tla`], work);
    const out = (r.stdout || '') + (r.stderr || '');
    return r.status === 0 && !/\*\*\* Errors|Could not parse|parse error|Fatal errors|Semantic errors/i.test(out);
  } finally { rmSync(work, { recursive: true, force: true }); }
}

/**
 * TLC's value for each expression (a = TRUE, b = FALSE, n = 7, s = "x"), or
 * 'error' when TLC stops with an error evaluating it.
 */
export function tlcValues(exprs) {
  const work = mkdtempSync(join(tmpdir(), 'sg-tlc-'));
  const one = (list) => {
    const defs = list.map((e, i) => `ASSUME PrintT(<<"E", ${i}, ${e}>>)`).join('\n');
    writeFileSync(join(work, 'V.tla'), `---- MODULE V ----\nEXTENDS Integers, TLC\na == TRUE\nb == FALSE\nn == 7\ns == "x"\nVARIABLE x\n${defs}\nInit == x = 0\nNext == UNCHANGED x\n====\n`);
    writeFileSync(join(work, 'V.cfg'), 'INIT Init\nNEXT Next\n');
    return run(['tlc2.TLC', '-workers', '1', '-deadlock', '-cleanup', '-config', 'V.cfg', 'V'], work);
  };
  try {
    const out = new Array(exprs.length).fill('error');
    const r = one(exprs);
    if (/No error has been found/.test(r.stdout || '')) {
      for (const m of (r.stdout || '').matchAll(/<<"E", (\d+), (.*)>>/g)) out[Number(m[1])] = parseTla(m[2]);
      return out;
    }
    // Something stopped TLC: evaluate one at a time.
    return exprs.map((e) => {
      const r1 = one([e]);
      const m = /<<"E", 0, (.*)>>/.exec(r1.stdout || '');
      return /No error has been found/.test(r1.stdout || '') && m ? parseTla(m[1]) : 'error';
    });
  } finally { rmSync(work, { recursive: true, force: true }); }
}
const parseTla = (t) => (t === 'TRUE' ? true : t === 'FALSE' ? false : /^-?\d+$/.test(t) ? Number(t) : JSON.parse(t));

if (process.argv[1] === fileURLToPath(import.meta.url) && process.argv.includes('--write')) {
  if (!java()) { console.error('tlc-oracle: Java or .tools/tla2tools.jar is missing'); process.exit(2); }
  mkdirSync(GOLDEN, { recursive: true });
  for (const { file, model } of models()) {
    const g = tlcGraph(model.twin);
    writeFileSync(join(GOLDEN, file), JSON.stringify(g) + '\n');
    console.log(`tlc-oracle: ${model.twin}: ${g.states.length} states, ${g.edges.length} steps -> site/test/golden/state-graph/${file}`);
  }
}
