#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Structural cross-check of Tier A lab data (AUTHORING §7.11, §10 labs.yml).
// `./tla labs --check` proves the committed data is what TLC produces today; this script checks
// that the data is internally consistent, so a lab cannot show a verdict its own graph contradicts:
//   - lab, key, variant, jar (the first 8 hex digits of the tools.lock SHA-256), vars present;
//   - state ids unique; init non-empty; every edge, trace and loopTo id names a state;
//   - each consecutive trace pair is an edge of the graph;
//   - a lasso (loopTo) closes: an edge leads from the last trace state back to loopTo, and loopTo
//     lies on the trace;
//   - a loopTo equal to the last trace state is a stuttering end (TLC dumps no stuttering self-loop);
//   - every scheduler-lab state that the trace's loop passes through, and every action label on
//     it, is consistent with the ENABLED rule (an action is enabled where an edge with that label
//     leads to a different state): each loop step is an enabled action at its source state;
//   - budgets: at most 2,000 states (labgen's own check repeats the gzip budget).
// The full fair-component cross-check against TLC liveness runs is site/test-fixtures/regen-scheduler.mjs,
// and the lasso evaluator's is site/test-fixtures/regen-lasso.mjs; labs.yml runs both with --check.

import { readFileSync, readdirSync, statSync, existsSync } from 'node:fs';
import { join, relative } from 'node:path';
import { ROOT, Findings } from './lib.mjs';

const f = new Findings('labs-data-check');
const lock = readFileSync(join(ROOT, 'tools.lock'), 'utf8');
const jar8 = (/^tla2tools\.sha256\s*=\s*(\S+)/m.exec(lock)?.[1] || '').slice(0, 8);
const KINDS = new Set(['invariant', 'property', 'deadlock', 'pass', 'error']);

function walk(d) {
  if (!existsSync(d)) return [];
  return readdirSync(d).flatMap((n) => { const p = join(d, n); return statSync(p).isDirectory() ? walk(p) : n.endsWith('.json') ? [p] : []; });
}

let n = 0;
for (const file of walk(join(ROOT, 'labs/data')).sort()) {
  const rel = relative(ROOT, file).replace(/\\/g, '/');
  let d;
  try { d = JSON.parse(readFileSync(file, 'utf8')); } catch (e) { f.error(rel, 1, `not valid JSON: ${e.message}`); continue; }
  n++;
  for (const k of ['lab', 'key', 'variant', 'jar', 'vars', 'init', 'states', 'edges']) if (!(k in d)) f.error(rel, 0, `missing field "${k}"`);
  if (!Array.isArray(d.states) || !Array.isArray(d.edges)) continue;
  const labDir = rel.split('/')[2];
  if (d.lab !== labDir) f.error(rel, 0, `lab is "${d.lab}" but the file sits under labs/data/${labDir}/`);
  if (d.jar !== jar8) f.error(rel, 0, `jar is "${d.jar}", but tools.lock pins ${jar8}…; regenerate with ./tla labs`);
  if (d.states.length > 2000) f.error(rel, 0, `${d.states.length} states, over the 2,000-state lab budget (§7.11)`);
  const ids = new Set();
  for (const s of d.states) { if (ids.has(s.id)) f.error(rel, 0, `duplicate state id ${s.id}`); ids.add(s.id); }
  if (!d.init.length) f.error(rel, 0, 'no initial state');
  for (const i of d.init) if (!ids.has(i)) f.error(rel, 0, `init names unknown state ${i}`);
  const out = new Map();
  for (const e of d.edges) {
    if (!ids.has(e.from) || !ids.has(e.to)) { f.error(rel, 0, `edge ${e.from} -> ${e.to} names an unknown state`); continue; }
    if (!out.has(e.from)) out.set(e.from, []);
    out.get(e.from).push(e);
  }
  const hasEdge = (a, b) => (out.get(a) || []).some((e) => e.to === b);
  const tr = d.trace || [];
  for (const t of tr) if (!ids.has(t)) f.error(rel, 0, `trace names unknown state ${t}`);
  for (let k = 1; k < tr.length; k++) if (!hasEdge(tr[k - 1], tr[k])) f.error(rel, 0, `trace step ${k}: no edge ${tr[k - 1]} -> ${tr[k]} in the graph`);
  if (tr.length && !d.init.includes(tr[0])) f.error(rel, 0, `trace starts in state ${tr[0]}, which is not initial`);
  const v = d.verdict;
  if (v) {
    if (!KINDS.has(v.kind)) f.error(rel, 0, `unknown verdict kind "${v.kind}"`);
    if (v.holds === false && v.kind !== 'pass' && !tr.length) f.warn(rel, 0, `verdict ${v.kind} ${v.name || ''} is violated but the data has no trace`);
  }
  if (d.loopTo !== undefined && d.loopTo !== null) {
    if (!tr.includes(d.loopTo)) f.error(rel, 0, `loopTo ${d.loopTo} is not on the trace`);
    // loopTo equal to the last state is a stuttering end: TLC dumps no self-loop for stuttering.
    if (tr.length && tr[tr.length - 1] !== d.loopTo && !hasEdge(tr[tr.length - 1], d.loopTo)) f.error(rel, 0, `lasso does not close: no edge ${tr[tr.length - 1]} -> ${d.loopTo}`);
  }
  // ENABLED rule along the loop (scheduler and lasso labs).
  if ((d.lab === 'scheduler' || d.lab === 'lasso') && d.loopTo != null && tr.length) {
    const loop = tr.slice(tr.indexOf(d.loopTo)).concat([d.loopTo]);
    for (let k = 1; k < loop.length; k++) {
      const steps = (out.get(loop[k - 1]) || []).filter((e) => e.to === loop[k]);
      const enabled = new Set((out.get(loop[k - 1]) || []).filter((e) => e.to !== e.from).map((e) => e.action));
      if (loop[k] !== loop[k - 1] && !steps.some((e) => enabled.has(e.action))) f.error(rel, 0, `loop step ${loop[k - 1]} -> ${loop[k]} is taken by no action enabled at ${loop[k - 1]} (ENABLED rule, §7.11)`);
    }
  }
}
console.log(`labs-data-check: ${n} lab data files`);
process.exit(f.finish());
