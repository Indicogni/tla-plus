// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Lasso Lab: the evaluator agrees with TLC (recorded by
// site/test-fixtures/regen-lasso.mjs on the pinned jar), the prefix judge
// follows its definition, and the lab reads every committed lasso lab file.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync, statSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { OPS, FIXTURES, evaluate, judgePrefix, unroll, loopIndex, checkLasso, paths } from '../assets/labs/lasso.js';
import { formatValue } from '../lib/tla-value.mjs';

const HERE = dirname(fileURLToPath(import.meta.url));
const REPO = join(HERE, '..', '..');
const XCHECK = JSON.parse(readFileSync(join(REPO, 'site', 'test-fixtures', 'lasso', 'tlc-verdicts.json'), 'utf8'));
const lock = readFileSync(join(REPO, 'tools.lock'), 'utf8');

function* lassos(max) {
  for (let n = 1; n <= max; n++) for (let loop = 0; loop < n; loop++) for (let bits = 0; bits < 1 << (2 * n); bits++) {
    const p = [], q = [];
    for (let i = 0; i < n; i++) { p.push(!!(bits & (1 << i))); q.push(!!(bits & (1 << (n + i)))); }
    yield { p, q, loop };
  }
}

test('lasso: the TLC cross-check is from the pinned jar and covers every row', () => {
  assert.ok(lock.includes(`tla2tools.sha256 = ${XCHECK.jar}`), 'recorded verdicts come from the jar pinned in tools.lock (rerun regen-lasso.mjs)');
  assert.deepEqual(Object.keys(XCHECK.formulas), OPS.map((o) => o.id));
  assert.ok(XCHECK.sweep.maxStates >= 4);
  assert.equal(XCHECK.sweep.lassos, [...lassos(XCHECK.sweep.maxStates)].length);
  for (const o of OPS) {
    assert.equal(XCHECK.sweep.rows[o.id], 'pass', `TLC agrees with the evaluator on every lasso of up to ${XCHECK.sweep.maxStates} states for ${o.f}`);
    assert.equal(XCHECK.sweep.flippedAnswer[o.id], 'caught', `the sweep for ${o.f} can fail`);
  }
});

test('lasso: every shipped example lasso has TLC verdicts, and the evaluator matches them', () => {
  assert.deepEqual(XCHECK.fixtures.map((f) => f.id), FIXTURES.map((f) => f.id), 'FIXTURES and the recorded TLC runs list the same lassos (rerun regen-lasso.mjs)');
  for (const fx of FIXTURES) {
    const rec = XCHECK.fixtures.find((f) => f.id === fx.id);
    assert.deepEqual({ p: rec.p, q: rec.q, loop: rec.loop }, { p: fx.p, q: fx.q, loop: fx.loop }, `${fx.id}: the shipped lasso is the one TLC checked`);
    const ev = evaluate(fx);
    for (const o of OPS) assert.equal(ev[o.id].holds, rec.tlc[o.id], `${fx.id} ${o.f}`);
  }
  // Between them the examples show every row both holding and failing.
  for (const o of OPS) {
    const seen = new Set(FIXTURES.map((fx) => evaluate(fx)[o.id].holds));
    assert.equal(seen.size, 2, `${o.f} holds on some example and fails on another`);
  }
});

test('lasso: the per-state timeline is the formula on each suffix', () => {
  // Rotating a lasso so that it starts at position i must give at[i].
  for (const l of lassos(3)) {
    const ev = evaluate(l);
    const n = l.p.length;
    for (let i = 0; i < n; i++) {
      const order = unroll(l, n + (n - l.loop) + 1).slice(i);
      // Suffix from i as its own lasso: positions i..n-1, looping where the original loops.
      const sp = [], sq = [];
      for (let j = i; j < n; j++) { sp.push(l.p[j]); sq.push(l.q[j]); }
      const suffix = i <= l.loop ? { p: sp, q: sq, loop: l.loop - i } : { p: [...sp, ...l.p.slice(l.loop, i)], q: [...sq, ...l.q.slice(l.loop, i)], loop: 0 };
      const se = evaluate(suffix);
      for (const o of OPS) assert.equal(ev[o.id].at[i], se[o.id].holds, `${JSON.stringify(l)} ${o.f} from ${i} (${order.join(',')})`);
    }
  }
});

test('lasso: the prefix judge decides exactly when every continuation agrees', () => {
  for (const l of lassos(2)) {
    for (let k = 1; k <= 4; k++) {
      const pre = unroll(l, k);
      const verdict = judgePrefix(l, k);
      for (const o of OPS) {
        const seen = new Set();
        // Every continuation: the prefix, then any lasso of one or two states.
        for (const ext of lassos(2)) {
          const c = { p: [...pre.map((j) => l.p[j]), ...ext.p], q: [...pre.map((j) => l.q[j]), ...ext.q], loop: k + ext.loop };
          seen.add(evaluate(c)[o.id].holds);
        }
        const want = seen.size === 2 ? 'open' : seen.has(true) ? 'satisfied' : 'violated';
        assert.equal(verdict[o.id], want, `${JSON.stringify(l)} k=${k} ${o.f}`);
      }
    }
  }
});

test('lasso: shape checks and loop positions', () => {
  assert.throws(() => checkLasso({ p: [], q: [], loop: 0 }));
  assert.throws(() => checkLasso({ p: [true], q: [], loop: 0 }));
  assert.throws(() => checkLasso({ p: [true, false], q: [true, false], loop: 2 }));
  assert.deepEqual(unroll({ p: [1, 0, 0], q: [0, 0, 0], loop: 1 }, 7), [0, 1, 2, 1, 2, 1, 2]);
  assert.deepEqual(unroll({ p: [1, 0], q: [0, 0], loop: 1 }, 4), [0, 1, 1, 1]);
  assert.equal(loopIndex([1, 2, 3], 1), 0);
  assert.equal(loopIndex([1, 2, 3], 3), 2, 'a loop to the last state stutters there');
  assert.equal(loopIndex([1, 2, 3], undefined), null);
  assert.equal(loopIndex([1, 2, 3], 9), null);
});

function walk(d) {
  return readdirSync(d).flatMap((e) => (statSync(join(d, e)).isDirectory() ? walk(join(d, e)) : [join(d, e)]));
}

test('lasso: every committed lasso lab file is a lasso the lab can read', () => {
  const dir = join(REPO, 'labs', 'data', 'lasso');
  if (!existsSync(dir)) return;
  const files = walk(dir).filter((f) => f.endsWith('.json'));
  assert.ok(files.length > 0);
  for (const f of files) {
    const d = JSON.parse(readFileSync(f, 'utf8'));
    assert.equal(d.lab, 'lasso');
    assert.ok(Array.isArray(d.trace) && d.trace.length, `${f}: has a trace`);
    const ids = new Set(d.states.map((s) => s.id));
    for (const id of d.trace) assert.ok(ids.has(id), `${f}: trace state ${id} is in the graph`);
    if (d.loopTo !== undefined) assert.notEqual(loopIndex(d.trace, d.loopTo), null, `${f}: loopTo is on the trace`);
    // Paths for "paint where" are lookups into TLC's values.
    const ps = paths(d.vars, d.trace.map((id) => d.states.find((s) => s.id === id).v), formatValue);
    assert.ok(ps.length >= d.vars.length);
  }
});

test('lasso: the stylesheet takes every colour from the course tokens', () => {
  const css = readFileSync(join(REPO, 'site', 'assets', 'labs', 'lasso.css'), 'utf8').replace(/\/\*[\s\S]*?\*\//g, '');
  assert.ok(!/url\(|@import/i.test(css), 'loads no resources');
  assert.ok(!/#[0-9a-f]{3,8}\b|\b(rgba?|hsla?)\(/i.test(css), 'sets no colour of its own');
});
