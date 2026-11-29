// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Spot the Plausible Lie: the data contract (labgen's enrich() and
// snippetsData()), the item normaliser, and the helpers that point from TLC's
// trace into the source.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync, statSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { TAG_GROUPS, definitionLines, actionName, itemsOf, headline, scoreFlags } from '../assets/labs/plausible-lie.js';
import { enrich, frontMatter, cfgOfKey, snippetsData } from '../lib/labgen.mjs';

const HERE = dirname(fileURLToPath(import.meta.url));
const REPO = join(HERE, '..', '..');
const course = JSON.parse(readFileSync(join(REPO, 'site', 'course.json'), 'utf8'));
const walk = (d) => readdirSync(d).flatMap((e) => (statSync(join(d, e)).isDirectory() ? walk(join(d, e)) : [join(d, e)]));
const dataDir = join(REPO, 'labs', 'data', 'plausible-lie');
const files = existsSync(dataDir) ? walk(dataDir).filter((f) => f.endsWith('.json')) : [];

test('plausible-lie: the tag groups are exactly the fixed taxonomy', () => {
  assert.deepEqual(TAG_GROUPS.flatMap(([, t]) => t).sort(), [...course.ai_tags].sort());
});

test('plausible-lie: helpers', () => {
  const src = ['---- MODULE M ----', 'Init == x = 0', '', '\\* bump', 'Inc(c) ==', '    /\\ x < 3', "    /\\ x' = x + 1", '', 'Next == Inc(1)', '===='];
  assert.deepEqual(definitionLines(src, 'Inc'), [5, 7]);
  assert.deepEqual(definitionLines(src, 'Init'), [2, 2]);
  assert.equal(definitionLines(src, 'Nope'), null);
  assert.equal(actionName('Acquire(c2)'), 'Acquire');
  assert.equal(actionName('Tick'), 'Tick');
  assert.deepEqual(scoreFlags([3, 7, 9], [7, 8]), { hit: [7], extra: [3, 9], missed: [8] });
  assert.equal(headline({ output: ['15-ai3  X.cfg', 'parse ok', 'model check: invariant I violated; trace has 3 states'] }), 'model check: invariant I violated; trace has 3 states');
  assert.equal(headline({ verdict: { kind: 'invariant', name: 'I', holds: false } }), 'I violated');
  assert.deepEqual(frontMatter('---\nid: 15-ai3\ntags: [a, b]\n---\nbody'), { id: '15-ai3', tags: ['a', 'b'] });
  assert.equal(cfgOfKey('15-x/ai/3-y/output/M'), 'chapters/15-x/ai/3-y/output/M.cfg');
  assert.equal(cfgOfKey('solutions/15-x/M'), 'solutions/chapters/15-x/M.cfg');
});

test('plausible-lie: every committed lab file carries what the lab needs, matching the repository', async () => {
  assert.ok(files.length > 0);
  for (const f of files) {
    const d = JSON.parse(readFileSync(f, 'utf8'));
    assert.equal(d.lab, 'plausible-lie');
    // enrich() is what ./tla labs runs: committed data must equal it (else run ./tla labs).
    const again = await enrich(JSON.parse(JSON.stringify({ ...d, source: undefined, item: undefined, message: undefined, output: undefined, taxonomy: undefined })), REPO);
    for (const k of ['source', 'item', 'message', 'output', 'taxonomy']) assert.deepEqual(d[k], again[k], `${f}: ${k} is current`);
    assert.ok(d.source && d.source.lines.length > 0, 'has the source');
    assert.equal(d.source.lines[0].includes('UNTRUSTED FIXTURE'), true, 'the source starts with the untrusted banner');
    assert.ok(d.item && d.item.id && Array.isArray(d.item.tags) && d.item.tags.every((t) => course.ai_tags.includes(t)));
    assert.deepEqual(d.taxonomy, course.ai_tags);
    const [it] = itemsOf(d);
    assert.ok(it.trace && it.trace.steps.length === d.trace.length, 'the trace becomes steps');
    const last = it.trace.steps[it.trace.steps.length - 1];
    const def = definitionLines(it.source.lines, actionName(last.action));
    assert.ok(def, `${f}: the last step's action ${last.action} is defined in the source`);
  }
});

test('plausible-lie: the lease lock points at its Acquire guard', () => {
  const f = files.find((x) => x.includes('3-lease-lock'));
  if (!f) return;
  const [it] = itemsOf(JSON.parse(readFileSync(f, 'utf8')));
  const def = definitionLines(it.source.lines, 'Acquire');
  assert.match(it.source.lines[def[0] - 1], /^Acquire\(c\) ==/);
  assert.ok(it.source.lines.slice(def[0] - 1, def[1]).some((l) => /~Live\(c\)/.test(l)), 'the guard is inside the pointed range');
  assert.equal(it.item.tags[0], 'missing-enabling-condition');
});

test('plausible-lie: a snippets file (chapter 02 fixture) is current and normalises to one item per snippet', async () => {
  const fx = join(REPO, 'site', 'test-fixtures', 'plausible-lie', '02-ai1.json');
  const d = JSON.parse(readFileSync(fx, 'utf8'));
  const again = await snippetsData('chapters/02-actions-are-formulas/ai/1-spot-the-hallucination', REPO, d.jar);
  assert.deepEqual(d, JSON.parse(JSON.stringify(again)), 'the fixture matches the repository (regenerate with labgen --snippets)');
  const items = itemsOf(d);
  assert.equal(items.length, d.snippets.length);
  for (const it of items) {
    assert.ok(it.source.lines[0].includes('UNTRUSTED FIXTURE'));
    assert.ok(it.item.tags.length === 1 && course.ai_tags.includes(it.item.tags[0]));
    assert.ok(Array.isArray(it.item.lines));
    for (const n of it.item.lines) assert.ok(n >= 1 && n <= it.source.lines.length);
    assert.ok(it.output && /^(parse error|model check):/.test(headline(it)), `${it.title}: ./tla's report has a headline`);
  }
  assert.ok(items.some((it) => it.trace), 'an error snippet keeps its trace');
});

test('plausible-lie: the stylesheet takes every colour from the course tokens', () => {
  const css = readFileSync(join(REPO, 'site', 'assets', 'labs', 'plausible-lie.css'), 'utf8').replace(/\/\*[\s\S]*?\*\//g, '');
  assert.ok(!/url\(|@import/i.test(css), 'loads no resources');
  assert.ok(!/#[0-9a-f]{3,8}\b|\b(rgba?|hsla?)\(/i.test(css), 'sets no colour of its own');
});

test('plausible-lie: shipped modules use textContent only', () => {
  for (const m of ['plausible-lie', 'lasso', 'scheduler']) {
    const js = readFileSync(join(REPO, 'site', 'assets', 'labs', `${m}.js`), 'utf8').replace(/\/\/[^\n]*|\/\*[\s\S]*?\*\//g, '');
    assert.ok(!/innerHTML|insertAdjacentHTML|outerHTML|document\.write|\beval\s*\(|new Function|\.style\s*=|setAttribute\(\s*['"]style/.test(js), `${m}.js writes no markup or styles from strings`);
  }
});
