// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Filmstrip & Shadow (AUTHORING.md §9.3, §9.4): node --test site/test/
// The film's arithmetic on TLC's own data: frames from a trace, how a trace
// ends, steps that stutter at a frame rate, and dropped repeated frames.
// Data: the committed 11-refinement lab file, the 09 lasso files, and two
// fixtures written by `./tla labs` on the pinned jar (a scratch root with
// `@lab: filmstrip` on chapter 04's HourMinuteClock.cfg and TravelClock.cfg):
// site/test/fixtures/labs/filmstrip-*.json.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { steps, lowerRate, fromTrace } from '../assets/labs/filmstrip.js';

const HERE = dirname(fileURLToPath(import.meta.url));
const REPO = join(HERE, '..', '..');
const load = (p) => JSON.parse(readFileSync(p, 'utf8'));
const byId = (d) => new Map(d.states.map((s) => [s.id, s]));

/** Follow the first step out of each state, as "Take 10 steps" does. */
function walk(d, n) {
  const out = new Map();
  for (const e of d.edges) if (e.from !== e.to && !out.has(e.from)) out.set(e.from, e);
  const frames = [{ id: d.init[0], action: '' }];
  for (let k = 0; k < n; k++) { const e = out.get(frames[frames.length - 1].id); frames.push({ id: e.to, action: e.action }); }
  return frames;
}

test('frame rate: the hour hand of a minute clock films as an hour clock', () => {
  const d = load(join(HERE, 'fixtures', 'labs', 'filmstrip-HourMinuteClock.json'));
  assert.equal(d.states.length, 720);
  const S = byId(d);
  const frames = walk(d, 70);
  assert.equal(lowerRate(S, frames, ['hr', 'min']).length, 71, 'watching everything, every state is a frame');
  const hr = lowerRate(S, frames, ['hr']);
  assert.equal(hr.length, 2, 'watching hr only: noon, then one o’clock');
  assert.deepEqual(hr.map((g) => S.get(frames[g.first].id).v.hr), [12, 1]);
  const st = steps(S, frames, ['hr'], d.vars);
  assert.equal(st.filter((s) => s && !s.stutter).length, 1, 'one step moves the hour hand');
  assert.ok(st.slice(1).filter((s) => s.stutter).every((s) => s.hidden.includes('min')), 'every stutter changed only min');
  assert.equal(frames[60].action, 'TickHour');
});

test('frame rate: TLC’s ZoneBack trace for TravelClock', () => {
  const d = load(join(HERE, 'fixtures', 'labs', 'filmstrip-TravelClock.json'));
  const f = fromTrace(d);
  assert.equal(f.frames.length, d.trace.length);
  assert.equal(f.tail.kind, 'cut');
  assert.equal(f.frames[1].action, 'ZoneBack');
  const S = byId(d);
  const st = steps(S, f.frames, ['hr'], d.vars);
  assert.equal(st[1].stutter, false, 'the hour hand moves backwards: not a stutter at the hour rate');
});

test('shadow: BackupShadowKV’s mapping, as TLC evaluated it', () => {
  const d = load(join(REPO, 'labs', 'data', 'filmstrip', '11-refinement', 'specs', 'BackupShadowKV.film.json'));
  const shadow = d.vars.filter((v) => v.startsWith('shadow_'));
  assert.deepEqual(shadow, ['shadow_store']);
  const f = fromTrace(d);
  assert.equal(f.frames.length, d.trace.length);
  assert.equal(f.tail.kind, 'cut', 'a safety counterexample ends where TLC stopped');
  for (let k = 1; k < f.frames.length; k++) assert.ok(d.edges.some((e) => e.from === f.frames[k - 1].id && e.to === f.frames[k].id && e.action === f.frames[k].action), `step ${k} is an edge of TLC's graph`);
  const S = byId(d);
  const abstract = lowerRate(S, f.frames, shadow);
  assert.ok(abstract.length < f.frames.length, 'some concrete steps are shadow stutters');
  const st = steps(S, f.frames, shadow, d.vars);
  assert.equal(st.slice(1).filter((s) => !s.stutter).length, abstract.length - 1);
});

test('lasso tails: back to a frame, or stuttering for ever', () => {
  for (const name of ['StuckLight.live', 'Lighthouse.settles-on-north']) {
    const d = load(join(REPO, 'labs', 'data', 'lasso', '09-eventually', 'specs', `${name}.json`));
    const f = fromTrace(d);
    const last = d.trace[d.trace.length - 1];
    if (last === d.loopTo) assert.equal(f.tail.kind, 'stutter', name);
    else { assert.equal(f.tail.kind, 'loop', name); assert.equal(f.frames[f.tail.to].id, d.loopTo, name); }
  }
});
