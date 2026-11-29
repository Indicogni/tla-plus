// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Trace Theater parser and lab-data tests: node --test site/test/*.test.mjs
// The corpus is real TLC output on the pinned jar (site/test/golden/traces/,
// written by site/test-fixtures/regen-traces.mjs).

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { parseTrace, show, changedAt, MAX_BYTES } from '../lib/trace-parse.mjs';
import { parseValue, ValueSyntaxError, MAX_INTERVAL, MAX_DEPTH } from '../lib/tla-value.mjs';
import { convert } from '../lib/labgen.mjs';
import { fuzz } from './fuzz-trace.mjs';

const HERE = dirname(fileURLToPath(import.meta.url));
const REPO = join(HERE, '..', '..');
const G = (f) => readFileSync(join(HERE, 'golden', 'traces', f), 'utf8');
const plainName = (a) => a.replace(/"/g, ''); // -dumpTrace json prints model-value parameters as strings

const CASES = {
  invariant: { verdict: { kind: 'invariant', name: 'NeverDry' }, loop: null },
  deadlock: { verdict: { kind: 'deadlock', name: '' }, loop: null },
  lasso: { verdict: { kind: 'property', name: 'EventuallyDry' } },
  stutter: { verdict: { kind: 'property', name: 'EventuallyDry' }, loop: { stutter: true } },
};

for (const [variant, want] of Object.entries(CASES)) {
  test(`trace-parse: ${variant} reads the same from plain, -tool and -dumpTrace json output`, () => {
    const text = G(`${variant}.txt`);
    const plain = parseTrace(text), tool = parseTrace(G(`${variant}.tool.txt`)), json = parseTrace(G(`${variant}.json`));
    for (const r of [plain, tool, json]) assert.ok(r.ok, r.error);
    assert.equal(plain.format, 'tlc-text');
    assert.equal(tool.format, 'tlc-tool');
    assert.equal(json.format, 'tlc-json');
    // State count straight from TLC's own text: headers that carry an action.
    const headers = (text.match(/^State \d+: </gm) || []).length;
    assert.equal(plain.steps.length, headers);
    assert.equal(tool.steps.length, headers);
    assert.equal(json.steps.length, headers);
    assert.deepEqual(plain.verdict, want.verdict);
    assert.deepEqual(tool.verdict, want.verdict);
    assert.deepEqual(plain.steps.map((s) => s.action), tool.steps.map((s) => s.action));
    assert.deepEqual(json.steps.map((s) => plainName(s.action)), plain.steps.map((s) => s.action));
    // Plain and -tool values are identical, variable by variable.
    for (let k = 0; k < headers; k++) {
      for (const v of plain.vars) {
        assert.equal(show(tool.steps[k].vals[tool.vars.indexOf(v)]), show(plain.steps[k].vals[plain.vars.indexOf(v)]), `${variant} state ${k + 1} ${v}`);
        assert.ok(!('raw' in Object(plain.steps[k].vals[plain.vars.indexOf(v)])), `${v} parsed`);
      }
    }
    if ('loop' in want) for (const r of [plain, tool, json]) assert.deepEqual(r.loop, want.loop, r.format);
  });
}

test('trace-parse: a lasso is "back to state k" in every format, with its action', () => {
  const text = G('lasso.txt');
  const m = /^Back to state (\d+): <(\w+)\((\w+)\)/m.exec(text);
  assert.ok(m, 'TLC printed a lasso');
  for (const f of ['lasso.txt', 'lasso.tool.txt']) assert.deepEqual(parseTrace(G(f)).loop, { to: Number(m[1]), action: `${m[2]}(${m[3]})` }, f);
  assert.deepEqual(parseTrace(G('lasso.json')).loop, { to: Number(m[1]), action: `${m[2]}("${m[3]}")` });
});

test('trace-parse: records, sets, functions and model values come through typed', () => {
  const r = parseTrace(G('lasso.txt'));
  const at = (k, v) => r.steps[k].vals[r.vars.indexOf(v)];
  assert.deepEqual(at(0, 'duty'), { fn: [[{ mv: 'k1' }, 'idle'], [{ mv: 'k2' }, 'idle']] });
  assert.deepEqual(at(0, 'notes'), { rec: { last: 'none', seen: { set: [] } } });
  assert.equal(at(0, 'lit'), false);
  // changed variables only
  const ch = changedAt(r, 2).map((i) => r.vars[i]);
  assert.deepEqual(ch, ['fuel']);
});

test('trace-parse: the course\'s own trace files and lab data', () => {
  const key = '03-meet-tlc/specs/KitchenMeasures.neverfive';
  const facts = JSON.parse(readFileSync(join(REPO, 'generated', 'facts.json'), 'utf8')).facts[key];
  const eng = parseTrace(readFileSync(join(REPO, 'generated', 'traces', `${key}.json`), 'utf8'));
  const lab = parseTrace(readFileSync(join(REPO, 'labs', 'data', 'trace-theater', `${key}.json`), 'utf8'));
  for (const r of [eng, lab]) {
    assert.ok(r.ok, r.error);
    assert.equal(r.steps.length, facts.trace_states);
    assert.equal(r.verdict.name, facts.violated);
  }
  assert.deepEqual(eng.steps.map((s) => s.action), lab.steps.map((s) => s.action));
  const passLab = join(REPO, 'labs', 'data', 'interleavings', '00-the-bug-your-tests-wont-find', 'specs', 'Transfer.explore.json');
  if (existsSync(passLab)) assert.match(parseTrace(readFileSync(passLab, 'utf8')).error, /no trace/);
});

test('trace-parse: refuses with a message, never throws', () => {
  for (const bad of ['', '   ', 'hello', '{', '{"a":1}', '[1,2]', 'State 2: <A>\n/\\ x = 1', 'x'.repeat(MAX_BYTES + 1)]) {
    const r = parseTrace(bad);
    assert.equal(r.ok, false, bad.slice(0, 30));
    assert.ok(r.error.length > 10);
  }
  assert.equal(parseTrace(null).ok, false);
  // A value that does not parse is kept as raw text, not dropped.
  const r = parseTrace('State 1: <Initial predicate>\n/\\ x = {1, 2\n/\\ y = 3\n');
  assert.ok(r.ok);
  assert.deepEqual(r.steps[0].vals, [{ raw: '{1, 2' }, 3]);
});

test('tla-value: hostile input is bounded', () => {
  assert.throws(() => parseValue(`1..${MAX_INTERVAL + 1}`), ValueSyntaxError);
  assert.equal(parseValue(`1..${MAX_INTERVAL}`).set.length, MAX_INTERVAL);
  assert.throws(() => parseValue('<<'.repeat(MAX_DEPTH + 1)), ValueSyntaxError);
  const v = parseValue('[__proto__ |-> 1]');
  assert.ok(Object.prototype.hasOwnProperty.call(v.rec, '__proto__'));
  assert.equal(Object.getPrototypeOf(v.rec), Object.prototype);
  assert.equal(({}).polluted, undefined);
});

test('labgen: lab_bad_ ALIAS fields become TLC-evaluated marks, not variables', () => {
  const d = convert({ lab: 'interleavings', key: 'fixture/Lantern.marks', jar: 'x', dot: G('marks.dot') });
  assert.deepEqual(d.vars, ['fuel', 'lit', 'duty', 'notes']);
  assert.ok(d.states.every((s) => !Object.keys(s.v).some((k) => k.startsWith('lab_'))));
  // Cross-check TLC's marks against the definition (lit /\ fuel = 0) on the dumped values.
  const expect = d.states.filter((s) => s.v.lit === true && s.v.fuel === 0).map((s) => s.id).sort((a, b) => a - b);
  assert.ok(expect.length > 0);
  assert.deepEqual([...d.bad.BurningDry].sort((a, b) => a - b), expect);
});

test('fuzz: 1,500 mutated inputs, no crash, no pollution, bounded time', () => {
  const r = fuzz({ iterations: 1500, seed: 3 });
  assert.equal(r.iterations, 1500);
  assert.ok(r.ok > 100 && r.failed > 100, `both outcomes exercised (${r.ok} parsed, ${r.failed} refused)`);
});
