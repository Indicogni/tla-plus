// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Scheduler Game: the ENABLED rule, the SCC split, and the fair components,
// which must equal what TLC's liveness runs recorded for every switch setting
// (site/test-fixtures/regen-scheduler.mjs, pinned jar).

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync, statSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { NEXT, familyOf, actionFamilies, actionLabels, enabledSets, constraintsFor, sccs, fairComponents, judgeLoop, compact } from '../assets/labs/scheduler.js';
import { formatValue } from '../lib/tla-value.mjs';

const HERE = dirname(fileURLToPath(import.meta.url));
const REPO = join(HERE, '..', '..');
const lock = readFileSync(join(REPO, 'tools.lock'), 'utf8');
const walk = (d) => readdirSync(d).flatMap((e) => (statSync(join(d, e)).isDirectory() ? walk(join(d, e)) : [join(d, e)]));
const dataDir = join(REPO, 'labs', 'data', 'scheduler');
const files = existsSync(dataDir) ? walk(dataDir).filter((f) => f.endsWith('.json')) : [];
const models = files.map((f) => ({ f, d: JSON.parse(readFileSync(f, 'utf8')) }));

function combos(fams) {
  let out = [{}];
  for (const f of [NEXT, ...fams.filter((x) => x !== NEXT)]) {
    const opts = f === NEXT ? ['', 'WF'] : ['', 'WF', 'SF'];
    out = out.flatMap((c) => opts.map((o) => (o ? { ...c, [f]: o } : { ...c })));
  }
  return out;
}
const key = (fairness, refuse) => `${Object.entries(fairness).sort().map(([f, k]) => `${f}=${k}`).join(',')}|${refuse ?? ''}`;

test('scheduler: families, labels and the ENABLED rule (self-loops excluded)', () => {
  assert.equal(familyOf('Acquire(A)'), 'Acquire');
  assert.equal(familyOf('Go("NS")'), 'Go');
  assert.equal(familyOf('Tick'), 'Tick');
  const d = {
    init: [1], vars: ['x'],
    states: [{ id: 1, v: { x: 0 } }, { id: 2, v: { x: 1 } }],
    edges: [{ from: 1, to: 2, action: 'Inc' }, { from: 2, to: 2, action: 'Idle' }, { from: 2, to: 1, action: 'Reset' }],
  };
  assert.deepEqual(actionFamilies(d), ['Inc', 'Idle', 'Reset']);
  assert.deepEqual(actionLabels(d), ['Inc', 'Reset'], 'an action that only loops on a state is never enabled');
  const en = enabledSets(d);
  assert.deepEqual([...en.get(1)], ['Inc']);
  assert.deepEqual([...en.get(2)], ['Reset']);
  assert.equal(constraintsFor(d, { Idle: 'WF' }).length, 0);
  assert.deepEqual(constraintsFor(d, { [NEXT]: 'WF', Inc: 'SF' }).map((c) => c.name), ['WF_vars(Next)', 'SF_vars(Inc)']);
});

test('scheduler: SCCs, stuttering singletons and fairness on a small graph', () => {
  const succ = new Map([[1, [2]], [2, [3]], [3, [1, 4]], [4, []]]);
  assert.deepEqual(sccs([1, 2, 3, 4], succ).map((c) => c.join()).sort(), ['1,2,3', '4']);
  // A spinner: Flip toggles x; Go leaves for a sink only from x = 1.
  const d = {
    init: [1], vars: ['x'],
    states: [{ id: 1, v: { x: 0 } }, { id: 2, v: { x: 1 } }, { id: 3, v: { x: 9 } }],
    edges: [{ from: 1, to: 2, action: 'Flip' }, { from: 2, to: 1, action: 'Flip' }, { from: 2, to: 3, action: 'Go' }],
  };
  assert.deepEqual(fairComponents(d, {}), [[1, 2], [3]], 'no fairness: every SCC, and a sink that stutters');
  assert.deepEqual(fairComponents(d, { [NEXT]: 'WF' }), [[1, 2], [3]], 'the sink enables nothing, so stuttering there is fair');
  assert.deepEqual(fairComponents(d, { Go: 'WF' }), [[1, 2], [3]], 'Go flickers in the loop: weak fairness asks for nothing');
  assert.deepEqual(fairComponents(d, { Go: 'SF' }), [[1], [3]], 'strong fairness rules out the loop; stopping where Go is never enabled stays allowed');
  assert.deepEqual(fairComponents(d, { Flip: 'WF' }, 'Flip'), [[3]], 'refusing Flip under WF(Flip) leaves only the sink');
  const loop = judgeLoop(d, { Go: 'SF' }, [1, 2], ['Flip', 'Flip']);
  assert.equal(loop.fair, false);
  assert.equal(loop.broken[0].c.name, 'SF_vars(Go)');
  assert.equal(loop.broken[0].enabledIn, 1);
  assert.equal(judgeLoop(d, { Go: 'WF' }, [1, 2], ['Flip', 'Flip']).fair, true);
  assert.equal(judgeLoop(d, { [NEXT]: 'WF' }, [2], []).fair, false, 'stopping where a step is possible breaks WF(Next)');
  assert.equal(judgeLoop(d, { [NEXT]: 'WF' }, [3], []).fair, true);
});

test('scheduler: fair components equal TLC’s liveness runs for every switch setting', () => {
  const bases = models.filter(({ d }) => (d.variant || 'base') === 'base');
  assert.ok(bases.length > 0, 'there is scheduler lab data');
  for (const { d } of bases) {
    const recFile = join(REPO, 'site', 'test-fixtures', 'scheduler', `${d.key.split('/').join('__')}.json`);
    assert.ok(existsSync(recFile), `${d.key}: TLC cross-check recorded (run regen-scheduler.mjs)`);
    const rec = JSON.parse(readFileSync(recFile, 'utf8'));
    assert.ok(lock.includes(`tla2tools.sha256 = ${rec.jar}`), 'recorded on the pinned jar');
    assert.equal(rec.mutant, 'caught', 'the cross-check can fail');
    assert.deepEqual(rec.families, actionFamilies(d), 'same action families as the lab data');
    const want = combos(actionFamilies(d)).flatMap((f) => [null, ...actionLabels(d)].map((r) => key(f, r)));
    assert.deepEqual(rec.combos.map((c) => key(c.fairness, c.refuse)).sort(), want.sort(), 'every setting the lab offers was checked');
    for (const c of rec.combos) {
      assert.equal(c.tlc.stays, 'pass', `${key(c.fairness, c.refuse)}: TLC found no allowed behavior outside the components`);
      assert.equal(c.tlc.components.length, c.components.length);
      for (const v of c.tlc.components) assert.equal(v, 'violated', `${key(c.fairness, c.refuse)}: TLC found a behavior living in each component`);
      assert.deepEqual(fairComponents(d, c.fairness, c.refuse), c.components, `${key(c.fairness, c.refuse)}: the lab computes what TLC confirmed`);
    }
  }
});

test('scheduler: variants carry the fairness of their TLC run, on the same graph', () => {
  const byKey = new Map();
  for (const { d } of models) { if (!byKey.has(d.key)) byKey.set(d.key, []); byKey.get(d.key).push(d); }
  for (const [k, vs] of byKey) {
    const base = vs.find((v) => (v.variant || 'base') === 'base');
    for (const v of vs) {
      assert.deepEqual(v.states.map((s) => formatValue(s.v.pc ?? s.id)), base.states.map((s) => formatValue(s.v.pc ?? s.id)), `${k} ${v.variant}: fairness adds and removes no state`);
      assert.equal(v.edges.length, base.edges.length);
      assert.ok(v.fairness && typeof v.fairness === 'object', `${k} ${v.variant}: fairness recorded (labs/variants.json)`);
      for (const [f, kind] of Object.entries(v.fairness)) {
        assert.ok(f === NEXT || actionFamilies(base).includes(f), `${k} ${v.variant}: ${f} is an action family`);
        assert.ok(kind === 'WF' || kind === 'SF');
        if (f === NEXT) assert.equal(kind, 'WF', 'the switches offer WF on Next only');
      }
      assert.ok(typeof v.label === 'string' && v.label.length > 0);
    }
  }
});

test('scheduler: compact node text and a CSS that only uses tokens', () => {
  assert.equal(compact({ fn: [[{ mv: 'A' }, 'idle'], [{ mv: 'B' }, 'cs']] }, formatValue), 'A:idle B:cs');
  assert.equal(compact(false, formatValue), 'FALSE');
  assert.equal(compact({ rec: { NS: 'red' } }, formatValue), 'NS:red');
  const css = readFileSync(join(REPO, 'site', 'assets', 'labs', 'scheduler.css'), 'utf8').replace(/\/\*[\s\S]*?\*\//g, '');
  assert.ok(!/url\(|@import/i.test(css), 'loads no resources');
  assert.ok(!/#[0-9a-f]{3,8}\b|\b(rgba?|hsla?)\(/i.test(css), 'sets no colour of its own');
});
