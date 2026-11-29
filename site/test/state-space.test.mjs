// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// State Space Lab (AUTHORING.md §7.11, §9.4): node --test site/test/
// Count, grow, fold and induct only count and group TLC's states; these tests
// check that arithmetic on TLC's own data. Data: the committed chapter 05 lab
// file, and fixtures written by `./tla labs` on the pinned jar from chapter 12's
// cfgs (TwoPhaseCommit.n2 with an N = 3 variant; MCTaskBoard with and without
// its SYMMETRY; MCPetersonInductive.induct): site/test/fixtures/labs/state-space-*.json.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { canon, rename, families, fold, ctis, perLevel, compact, compactState, changes } from '../assets/labs/state-space.js';

const HERE = dirname(fileURLToPath(import.meta.url));
const REPO = join(HERE, '..', '..');
const fx = (n) => JSON.parse(readFileSync(join(HERE, 'fixtures', 'labs', `state-space-${n}.json`), 'utf8'));

test('values: canonical form ignores the order TLC printed sets and maps in', () => {
  assert.equal(canon({ set: [1, 2, { mv: 'p' }] }), canon({ set: [{ mv: 'p' }, 2, 1] }));
  assert.equal(canon({ fn: [[{ mv: 'a' }, 1], [{ mv: 'b' }, 2]] }), canon({ fn: [[{ mv: 'b' }, 2], [{ mv: 'a' }, 1]] }));
  assert.notEqual(canon('p'), canon({ mv: 'p' }));
  assert.deepEqual(rename({ fn: [[{ mv: 'w1' }, { mv: 'w2' }]] }, new Map([['w1', 'w2'], ['w2', 'w1']])), { fn: [[{ mv: 'w2' }, { mv: 'w1' }]] });
  assert.equal(compact({ rec: { p1: 'idle', p2: true } }), 'p1: idle, p2: TRUE');
  assert.equal(compactState(['a', 'b'], { v: { a: 1, b: { fn: [[{ mv: 'x' }, 'y']] } } }), 'a: 1 · b: [x: y]');
  assert.deepEqual(changes(['pc'], { v: { pc: { rec: { p1: 'idle', p2: 'w' } } } }, { v: { pc: { rec: { p1: 'idle', p2: 'c' } } } }), ['pc.p2 w → c']);
});

test('count: states per BFS level add up to TLC’s distinct count', () => {
  const d = JSON.parse(readFileSync(join(REPO, 'labs', 'data', 'state-space', '05-just-enough-set-theory', 'specs', 'SeatChart.json'), 'utf8'));
  const lv = perLevel(d);
  assert.equal(lv.reduce((a, b) => a + b, 0), d.states.length);
  assert.equal(lv[0], d.init.length);
});

test('fold: MCTaskBoard without symmetry groups onto TLC’s symmetric run by renaming workers', () => {
  const big = fx('MCTaskBoard.nosym'), small = fx('MCTaskBoard');
  assert.ok(families(big).some((f) => f.join() === 'w1,w2,w3'));
  const f = fold(big, small);
  assert.ok(f, 'every state renames onto a kept state');
  assert.deepEqual(f.family, ['w1', 'w2', 'w3']);
  assert.equal(f.groups.size, small.states.length);
  assert.equal([...f.groups.values()].flat().length, big.states.length);
  // Each member really is its representative after the renaming the lab shows.
  const S = new Map(big.states.map((s) => [s.id, s])), T = new Map(small.states.map((s) => [s.id, s]));
  for (const [rep, ids] of f.groups) for (const id of ids) {
    const m = f.via.get(id);
    for (const v of big.vars) assert.equal(canon(rename(S.get(id).v[v], m)), canon(T.get(rep).v[v]));
  }
});

test('grow: N = 2 and N = 3 are not a fold of each other', () => {
  const n2 = fx('TwoPhaseCommit.n2'), n3 = fx('TwoPhaseCommit.n2.n3');
  assert.equal(fold(n3, n2), null);
  assert.ok(n3.states.length > n2.states.length);
  for (const d of [n2, n3]) assert.equal(perLevel(d).reduce((a, b) => a + b, 0), d.states.length);
});

test('induct: counterexamples to induction are read off TLC’s marks and edges', () => {
  const d = fx('MCPetersonInductive.induct');
  const [mark] = Object.keys(d.bad);
  assert.equal(mark, 'MutualExclusion');
  const bad = new Set(d.bad[mark]);
  const c = ctis(d, mark);
  assert.ok(c.size > 0, 'MutualExclusion alone is not inductive in this model');
  for (const [id, es] of c) {
    assert.ok(!bad.has(id));
    assert.ok(es.every((e) => e.from === id && bad.has(e.to)));
  }
  // Every state that steps from unmarked to marked is listed.
  const want = new Set(d.edges.filter((e) => !bad.has(e.from) && bad.has(e.to)).map((e) => e.from));
  assert.deepEqual([...c.keys()].sort((a, b) => a - b), [...want].sort((a, b) => a - b));
  // Initial states are the candidate's states: none is marked.
  assert.ok(d.init.every((id) => !bad.has(id)));
});
