// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// State Graph Explorer, Tier B (AUTHORING.md §7.11): node --test site/test/
//  - the builder's grammar parses as SANY parses and evaluates as TLC evaluates
//    (a fixed corpus; rechecked against SANY and TLC when Java is available);
//  - every course builder model reaches exactly the states and labelled steps
//    that TLC reached for its TLA+ twin (committed goldens from TLC; rechecked
//    against a fresh TLC run when Java is available);
//  - the BFS cap, fan-out, domain and error reporting behave as the lab says;
//  - the shipped lab files keep to the CSP and token rules.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync, existsSync } from 'node:fs';
import { join } from 'node:path';
import { gzipSync } from 'node:zlib';
import * as core from '../assets/labs/state-graph-core.js';
import { crossCheckBuilder, convert } from '../lib/labgen.mjs';
import { java, models, tlcGraph, sanyAccepts, sanyModule, tlcValues, GOLDEN, REPO } from './tlc-oracle.mjs';

const ENV = { a: true, b: false, n: 7, s: 'x' };
const evalText = (t) => core.evaluate(core.parseExpr(t), ENV);

// [expression, what TLA+ says]: a value, 'error' (TLC stops) or 'parse' (SANY rejects).
const CORPUS = [
  ['1 + 2 * 3', 7], ['(1 + 2) % 3', 0], ['1 - 2 + 3', 2], ['1 + 2 - 3', 0], ['2 * 3 * 4', 24],
  ['-7 % 3', 2], ['(-7) % 3', 2], ['7 % 3', 1], ['-7 \\div 2', -3], ['(-7) \\div 2', -4], ['7 \\div 2', 3],
  ['- 1 * 2', -2], ['1 - - 2', 3], ['n = 7', true], ['n # 7', false], ['n /= 6', true], ['n <= 7 /\\ n >= 7', true],
  ['n < 7 \\/ n > 7', false], ['~ 1 = 2', true], ['~ a /\\ b', false], ['/\\ a /\\ ~b', true], ['\\/ b \\/ a', true],
  ['IF a THEN 1 ELSE 2 + 3', 1], ['IF b THEN 1 ELSE 2 + 3', 5], ['s = "x"', true], ['"x" # "y"', true],
  ['a = TRUE', true], ['FALSE /\\ (1 = "a")', false], ['TRUE \\/ (1 = "a")', true], ['n \\div 2 * 2', 'parse'],
  ['1 + 2 % 3', 'parse'], ['2 * 3 \\div 2', 'parse'], ['a /\\ b \\/ a', 'parse'], ['1 = 1 = 1', 'parse'],
  ['7 \\div 2 \\div 2', 'parse'], ['7 % 3 % 2', 'parse'], ['1 * - 2', 'parse'],
  ['1 = "a"', 'error'], ['TRUE /\\ 1', 'error'], ['a = 1', 'error'], ['1 \\div 0', 'error'], ['1 % 0', 'error'], ['1 % -2', 'error'],
  ['s < "y"', 'error'], ['IF 1 THEN 2 ELSE 3', 'error'], ['2147483647 + 1', 'error'],
];

test('builder grammar: the corpus means what TLA+ means', () => {
  for (const [t, want] of CORPUS) {
    if (want === 'parse') { assert.throws(() => core.parseExpr(t), core.ExprError, `${t} should not parse`); continue; }
    const tree = core.parseExpr(t);
    if (want === 'error') assert.throws(() => core.evaluate(tree, ENV), core.ExprError, `${t} should stop with an error`);
    else assert.deepEqual(core.evaluate(tree, ENV), want, t);
  }
});

test('builder grammar: SANY and TLC agree with the corpus', { skip: !java() && 'Java or the pinned jar is missing (set TLA_JAVA)' }, () => {
  for (const [t, want] of CORPUS) assert.equal(sanyAccepts(t), want !== 'parse', `SANY on ${t}`);
  const run = CORPUS.filter(([, w]) => w !== 'parse');
  const got = tlcValues(run.map(([t]) => t));
  run.forEach(([t, want], i) => assert.deepEqual(got[i], want, `TLC on ${t}`));
});

test('builder grammar: outside the grammar, a reason; never eval', () => {
  for (const t of ["x'", 'a => b', 'n \\in {1}', '{1, 2}', '[a |-> 1]', '<<1>>', '\\A x : TRUE', 'n ^ 2', 'n / 2', 'x \\foo y', 'IF a THEN 1', '(1 + 2', '"open']) {
    assert.throws(() => core.parseExpr(t), core.ExprError, t);
  }
  assert.throws(() => core.parseExpr(''), /empty/);
  assert.match(String((() => { try { core.parseExpr("light'"); } catch (e) { return e.message; } })()), /what changes/);
  for (const f of ['state-graph-core.js', 'state-graph-layout.js', 'state-graph.js', 'state-graph-builder.js', 'state-graph-worker.js', 'filmstrip.js', 'state-space.js']) {
    const src = readFileSync(join(REPO, 'site', 'assets', 'labs', f), 'utf8').replace(/\/\/[^\n]*|\/\*[\s\S]*?\*\//g, '');
    assert.doesNotMatch(src, /\beval\s*\(|new\s+Function|\.innerHTML\s*=|insertAdjacentHTML|setAttribute\(\s*['"]style|\.cssText|document\.write|localStorage/, f);
  }
});

test('builder models: schema, and the same graph as TLC\'s dump of each twin (committed goldens)', async () => {
  const list = models();
  assert.ok(list.length >= 5);
  for (const { file, model } of list) {
    assert.equal(model.schema, 'state-graph-model/1', file);
    assert.equal(model.id, file.replace(/\.json$/, ''), `${file}: id is the file name`);
    for (const k of ['title', 'description', 'twin']) assert.equal(typeof model[k], 'string', `${file}: ${k}`);
    assert.ok(existsSync(join(REPO, `chapters/${model.twin}.cfg`)), `${file}: twin cfg chapters/${model.twin}.cfg exists`);
    const g = join(GOLDEN, file);
    assert.ok(existsSync(g), `${file}: golden missing; run node site/test/tlc-oracle.mjs --write`);
    const r = await crossCheckBuilder(model, JSON.parse(readFileSync(g, 'utf8')));
    assert.deepEqual(r.problems, [], `${file} against TLC's ${model.twin}`);
  }
});

test('builder models: goldens are fresh against TLC', { skip: !java() && 'Java or the pinned jar is missing (set TLA_JAVA)' }, () => {
  for (const { file, model } of models()) {
    const fresh = tlcGraph(model.twin);
    const same = core.sameGraph(fresh, JSON.parse(readFileSync(join(GOLDEN, file), 'utf8')));
    assert.deepEqual(same.problems, [], `${file}: golden is stale; run node site/test/tlc-oracle.mjs --write`);
  }
});

test('cross-check catches a wrong model', async () => {
  const { model } = models().find((m) => m.model.id === 'TinyLock');
  const golden = JSON.parse(readFileSync(join(GOLDEN, 'TinyLock.json'), 'utf8'));
  const loose = JSON.parse(JSON.stringify(model));
  loose.actions.find((a) => a.name === 'TurnA').guard = 'TRUE'; // wheels no longer jam
  const r = await crossCheckBuilder(loose, golden);
  assert.equal(r.ok, false);
  assert.ok(r.problems.some((p) => /only in the builder/.test(p)));
  const renamed = JSON.parse(JSON.stringify(model));
  renamed.actions[0].name = 'SpinA';
  assert.ok((await crossCheckBuilder(renamed, golden)).problems.some((p) => /step only in/.test(p)), 'action labels are compared too');
});

test('BFS: fan-out, sets, domains, errors and the cap', () => {
  const base = { schema: 'state-graph-model/1', id: 'T', vars: [{ name: 'x', domain: { range: [0, 3] }, init: 0 }, { name: 'y', domain: { values: ['a', 'b'] }, init: 'a' }] };
  // blank update: every value of the domain, reported as a blank
  let r = core.run({ ...base, actions: [{ name: 'Up', guard: 'x < 3', updates: { x: { eq: 'x + 1' } } }] });
  assert.deepEqual(r.compiled.blanks, [{ action: 'Up', var: 'y' }]);
  assert.equal(r.data.states.length, 7); // (0, "a"), then x = 1..3 with either y
  // \in a set, with duplicates collapsed; an empty set disables the action
  r = core.run({ ...base, actions: [{ name: 'Pick', guard: 'TRUE', updates: { x: { in: ['1', '1', 'x'] }, y: 'unchanged' } }, { name: 'Never', guard: 'TRUE', updates: { x: { in: [] }, y: 'unchanged' } }] });
  assert.deepEqual(r.data.states.map((s) => s.v.x).sort(), [0, 1]);
  assert.ok(!r.data.edges.some((e) => e.action === 'Never'));
  // leaving the domain: kept, flagged, not explored further
  r = core.run({ ...base, actions: [{ name: 'Up', guard: 'TRUE', updates: { x: { eq: 'x + 1' }, y: 'unchanged' } }] });
  assert.deepEqual(r.data.outside.map((o) => [o.var, o.value]), [['x', 4]]);
  assert.equal(r.data.states.length, 5);
  // an evaluation error stops the search, as TLC does
  r = core.run({ ...base, actions: [{ name: 'Bad', guard: 'x = y', updates: { x: 'unchanged', y: 'unchanged' } }] });
  assert.match(r.data.error.msg, /cannot compare/);
  assert.equal(r.data.error.action, 'Bad');
  // the cap
  const big = { schema: 'state-graph-model/1', id: 'B', vars: [{ name: 'i', domain: { range: [0, 9999] }, init: 0 }, { name: 'j', domain: { range: [0, 9999] }, init: 0 }],
    actions: [{ name: 'I', guard: 'TRUE', updates: { i: { eq: '(i + 1) % 10000' }, j: 'unchanged' } }, { name: 'J', guard: 'TRUE', updates: { i: 'unchanged', j: { eq: '(j + 1) % 10000' } } }] };
  r = core.run(big);
  assert.equal(r.data.truncated, 'states');
  assert.equal(r.data.states.length, core.STATE_CAP);
});

test('model checks: field paths for the editor', () => {
  const c = core.compileModel({ vars: [{ name: 'IF', domain: { range: [2, 1] }, init: 0 }, { name: 'ok', domain: { values: ['a'] }, init: 'b' }],
    actions: [{ name: 'A', guard: 'zz = 1', updates: { ok: { eq: '"a" +' } } }, { name: 'A', guard: 'TRUE', updates: {} }] });
  const paths = c.errors.map((e) => e.path);
  for (const p of ['vars.0.name', 'vars.0.domain', 'vars.1.init', 'actions.0.guard', 'actions.0.updates.ok', 'actions.1.name']) assert.ok(paths.includes(p), p);
  assert.deepEqual(core.parseDomain('0..2'), { range: [0, 2] });
  assert.deepEqual(core.parseDomain('{"on", "off"}'), { values: ['on', 'off'] });
  assert.deepEqual(core.parseDomain('BOOLEAN'), { bool: true });
  for (const bad of ['', '2..0', '{1, 2}', '{"a", "a"}', 'Nat']) assert.throws(() => core.parseDomain(bad), core.ExprError, bad);
  assert.deepEqual(core.parseList('{1, "a", x + 1}').srcs, ['1', '"a"', 'x + 1']);
});

test('layout: one BFS depth per row, every state placed once', () => {
  for (const { model } of models()) {
    const { data } = core.run(model);
    const lay = core.layout(data);
    const placed = lay.rows.flat();
    assert.equal(placed.length, data.states.length);
    assert.equal(new Set(placed).size, placed.length);
    const { depth } = core.levels(data);
    for (const id of placed) assert.equal(lay.pos.get(id).row, depth.get(id));
    for (const e of data.edges) assert.ok(depth.get(e.to) <= depth.get(e.from) + 1, 'BFS depth');
  }
});

test('TLA+ view: every course model prints as a module SANY accepts', { skip: !java() && 'Java or the pinned jar is missing (set TLA_JAVA)' }, () => {
  for (const { model } of models()) assert.ok(sanyModule(model.id, core.toTla(model)), `${model.id}: SANY rejects the TLA+ view`);
  const blank = { id: 'Blank', vars: [{ name: 'x', domain: { range: [0, 1] }, init: 0 }], actions: [{ name: 'Any', guard: 'TRUE', updates: {} }] };
  assert.ok(sanyModule('Blank', core.toTla(blank)), 'a blank update still parses (TLC, not SANY, refuses it)');
});

test('Tier A data used by the viewer: lab data files carry what the module reads', () => {
  const root = join(REPO, 'labs', 'data', 'state-graph');
  const walk = (d) => readdirSync(d, { withFileTypes: true }).flatMap((e) => (e.isDirectory() ? walk(join(d, e.name)) : e.name.endsWith('.json') ? [join(d, e.name)] : []));
  for (const f of walk(root)) {
    const d = JSON.parse(readFileSync(f, 'utf8'));
    assert.ok(Array.isArray(d.vars) && Array.isArray(d.init) && d.init.length, f);
    const ids = new Set(d.states.map((s) => s.id));
    for (const e of d.edges) assert.ok(ids.has(e.from) && ids.has(e.to), `${f}: edge ${e.from}->${e.to}`);
    for (const id of d.trace || []) assert.ok(ids.has(id), `${f}: trace state ${id}`);
  }
});

test('lab assets: budgets, CSS tokens only, no resources', () => {
  const dir = join(REPO, 'site', 'assets', 'labs');
  const gz = (f) => gzipSync(readFileSync(join(dir, f))).length;
  const runtime = gzipSync(Buffer.concat(['runtime.js'].map((f) => readFileSync(join(dir, f))).concat([readFileSync(join(REPO, 'site', 'lib', 'tla-value.mjs'))]))).length;
  // The build's rule (DECISIONS: runtime plus any single lab module <= 30 KB gzipped) ...
  for (const f of ['state-graph.js', 'state-graph-builder.js', 'state-graph-core.js', 'state-graph-layout.js', 'state-graph-worker.js', 'filmstrip.js', 'state-space.js', 'state-graph.css', 'filmstrip.css', 'state-space.css']) {
    assert.ok(runtime + gz(f) <= 30 * 1024, `${f}: runtime + module ${((runtime + gz(f)) / 1024).toFixed(1)} KB gzipped`);
  }
  // ... and what a reading page loads in all. The builder pages (chapter 01) load
  // the builder and the evaluator on top: see DECISIONS, labs builder.
  const pages = { 'state-graph viewer': ['state-graph.js', 'state-graph-layout.js'], filmstrip: ['filmstrip.js'], 'state-space': ['state-space.js', 'state-graph-layout.js'] };
  for (const [name, files] of Object.entries(pages)) {
    const js = files.reduce((n, f) => n + gz(f), 0);
    assert.ok(runtime + js <= 30 * 1024, `${name}: runtime + modules ${((runtime + js) / 1024).toFixed(1)} KB gzipped`);
  }
  for (const f of ['state-graph.css', 'filmstrip.css', 'state-space.css']) {
    const t = readFileSync(join(dir, f), 'utf8').replace(/\/\*[\s\S]*?\*\//g, '');
    assert.doesNotMatch(t, /#[0-9a-f]{3,8}\b|\b(rgba?|hsla?)\(|url\(|@import/i, `${f}: colours come from tokens, nothing is loaded`);
    assert.match(readFileSync(join(dir, f), 'utf8'), /^\/\* SPDX-License-Identifier: MIT \*\//, `${f}: SPDX header`);
  }
});

test('labgen: --check-builder path agrees with the in-process check', async () => {
  const { model } = models().find((m) => m.model.id === 'PrintJob');
  const g = JSON.parse(readFileSync(join(GOLDEN, 'PrintJob.json'), 'utf8'));
  assert.equal((await crossCheckBuilder(model, g)).ok, true);
  assert.equal(typeof convert, 'function');
});

test('labgen: the no-JS view of a builder model is the builder’s own graph', async () => {
  const { renderModelStatic } = await import('../lib/labgen.mjs');
  for (const { model } of models()) {
    const r = renderModelStatic(model, { uid: 't' });
    const n = core.run(model).data.states.length;
    assert.match(n <= 40 ? r.svg : r.table, n <= 40 ? /^<svg class="lab-svg"/ : /<table/);
    assert.equal((r.table.match(/<tr><th scope="row">/g) || []).length, n, model.id);
    assert.doesNotMatch(r.svg + r.table, /style=/);
  }
});
