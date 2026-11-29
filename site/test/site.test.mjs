// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Site builder tests: node --test site/test/
// Goldens come from real TLC runs on the pinned jar (site/test/golden/, written
// by `GOLDEN=1 node site/test-fixtures/regen.mjs`).

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, cpSync, mkdtempSync, writeFileSync, rmSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { tmpdir } from 'node:os';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { parseValue, parseState, formatValue, canonical, ValueSyntaxError, unescapeDot } from '../lib/tla-value.mjs';
import { highlightTla } from '../lib/tla-highlight.mjs';
import { parseFrontMatter, render, parseCommit, splitBeats } from '../lib/md.mjs';
import { convert, renderStatic, checkBudget } from '../lib/labgen.mjs';
import * as lint from '../lib/lint.mjs';

const HERE = dirname(fileURLToPath(import.meta.url));
const SITE = join(HERE, '..');
const golden = (f) => readFileSync(join(HERE, 'golden', f), 'utf8');

/* ---------------- tla-value ---------------- */

test('tla-value: values exactly as TLC printed them on the pinned jar', () => {
  const cases = [
    ['(p1 :> "idle" @@ p2 :> "busy")', { fn: [[{ mv: 'p1' }, 'idle'], [{ mv: 'p2' }, 'busy']] }],
    ['[a |-> 1, b |-> {"x"}]', { rec: { a: 1, b: { set: ['x'] } } }],
    ['{<<p1, 1>>, <<p2, 1>>}', { set: [{ seq: [{ mv: 'p1' }, 1] }, { seq: [{ mv: 'p2' }, 1] }] }],
    ['<<>>', { seq: [] }],
    ['{}', { set: [] }],
    ['-1', -1],
    ['TRUE', true],
    ['"a \\"q\\" b"', 'a "q" b'],
    ['1..3', { set: [1, 2, 3] }],
  ];
  for (const [text, want] of cases) assert.deepEqual(parseValue(text), want, text);
  for (const [text] of cases.filter(([t]) => t !== '1..3')) assert.equal(formatValue(parseValue(text)), text, `round trip ${text}`);
});

test('tla-value: states, continuation lines, dot escapes', () => {
  assert.deepEqual(parseState('/\\ big = 0\n/\\ small = 3'), { big: 0, small: 3 });
  assert.deepEqual(parseState('x = 2'), { x: 2 });
  assert.deepEqual(parseState('/\\ pc = ( p1 :> "idle" @@\n     p2 :> "busy" )\n/\\ n = -1'), { pc: { fn: [[{ mv: 'p1' }, 'idle'], [{ mv: 'p2' }, 'busy']] }, n: -1 });
  assert.equal(unescapeDot('/\\\\ x = {\\"a\\"}\\n/\\\\ y = 1'), '/\\ x = {"a"}\n/\\ y = 1');
  assert.throws(() => parseValue('{1, 2'), ValueSyntaxError);
  assert.throws(() => parseValue('[a 1]'), ValueSyntaxError);
  assert.equal(formatValue({ raw: 'whatever TLC printed' }), 'whatever TLC printed');
});

test('tla-value: fuzz round trip and garbage never escapes as anything but ValueSyntaxError', () => {
  let seed = 7;
  const rnd = (n) => { seed = (seed * 1103515245 + 12345) & 0x7fffffff; return seed % n; };
  const gen = (d) => {
    const k = d > 3 ? rnd(4) : rnd(9);
    switch (k) {
      case 0: return rnd(200) - 100;
      case 1: return rnd(2) === 0;
      case 2: return ['a', 'b c', 'q"x', 'back\\slash', ''][rnd(5)];
      case 3: return { mv: ['p1', 'p2', 'w_3'][rnd(3)] };
      case 4: return { set: Array.from({ length: rnd(4) }, () => gen(d + 1)) };
      case 5: return { seq: Array.from({ length: rnd(4) }, () => gen(d + 1)) };
      case 6: { const r = {}; for (let i = 0; i < 1 + rnd(3); i++) r[`f${i}`] = gen(d + 1); return { rec: r }; }
      default: return { fn: Array.from({ length: 1 + rnd(3) }, (_, i) => [{ mv: `k${i}` }, gen(d + 1)]) };
    }
  };
  for (let i = 0; i < 2000; i++) {
    const v = gen(0);
    assert.equal(canonical(parseValue(formatValue(v))), canonical(v));
  }
  const alphabet = '{}[]()<>,|->:@"\\ aZ09_.-TRUEFALSE';
  for (let i = 0; i < 3000; i++) {
    const s = Array.from({ length: rnd(24) }, () => alphabet[rnd(alphabet.length)]).join('');
    try { parseValue(s); } catch (e) { assert.ok(e instanceof ValueSyntaxError, `${s}: ${e}`); }
  }
});

/* ---------------- labgen ---------------- */

test('labgen: converts a real TLC dot dump and trace into the §7.11 schema', () => {
  const data = convert({ lab: 'trace-theater', key: 'k', variant: 'base', jar: 'fdffef24', dot: golden('teatimer.dot'), trace: JSON.parse(golden('teatimer.trace.json')), verdict: { kind: 'invariant', name: 'NeverRunsLong', holds: false } });
  assert.deepEqual(data.vars, ['left', 'running']);
  assert.deepEqual(data.init, [1]);
  assert.deepEqual(data.states[0].v, { left: 0, running: false });
  assert.equal(data.trace.length, JSON.parse(golden('teatimer.trace.json')).counterexample.state.length);
  for (const [a, b] of data.trace.slice(1).map((id, k) => [data.trace[k], id])) assert.ok(data.edges.some((e) => e.from === a && e.to === b), `edge ${a}->${b}`);
  assert.equal(data.loopTo, undefined);
  assert.deepEqual(checkBudget(data).problems, []);
  const r = renderStatic(data, { uid: 't' });
  assert.match(r.svg, /^<svg class="lab-svg"/);
  assert.doesNotMatch(r.svg + r.table + r.trace, /style=/);
  assert.match(r.trace, /<ol class="trace-list">/);
});

/* ---------------- highlighter ---------------- */

test('highlight: operators carry ASCII, typeset glyph and spoken reading', () => {
  const html = highlightTla("Next == /\\ x' = x + 1\n        /\\ y \\in S \\* why\n");
  assert.match(html, /<span class="d">Next<\/span>/);
  assert.match(html, /<span class="oa" aria-hidden="true">\/\\<\/span><span class="ot w2" aria-hidden="true">∧<\/span><span class="vh">and<\/span>/);
  assert.match(html, /<span class="vh">prime<\/span>/);
  assert.match(html, /<span class="vh">in<\/span>/);
  assert.match(html, /<span class="c">\\\* why<\/span>/);
  assert.match(highlightTla('Spec == Init /\\ [][Next]_vars'), /<span class="vh">always<\/span>/);
  assert.match(highlightTla('(* --algorithm A\nbegin skip; end algorithm; *)'), /<span class="k">begin<\/span>/);
});

/* ---------------- markdown ---------------- */

test('front matter: subset accepted, everything else rejected', () => {
  const ok = parseFrontMatter('---\nid: 03-02\nminutes: 42   # core\nskills: [a, b]\ntitle: "A: b"\n---\nbody');
  assert.deepEqual(ok.errors, []);
  assert.deepEqual(ok.data, { id: '03-02', minutes: 42, skills: ['a', 'b'], title: 'A: b' });
  for (const bad of ['---\na:\n  b: 1\n---\n', '---\na: &x 1\n---\n', '---\na: |\n---\n', '---\na: [x, [y]]\n---\n', '---\na: 1\na: 2\n---\n', '---\nnot a pair\n---\n']) {
    assert.ok(parseFrontMatter(bad).errors.length, bad);
  }
});

test('markdown: subset renders, directives and data blocks are checked', () => {
  const errs = [];
  const ctx = { error: (m) => errs.push(m), fact: () => '16', lesson: (id) => (id === '03-01' ? { href: '/learn/tla-plus/03-meet-tlc/01-one-command/', title: 'One command' } : null) };
  const html = render('### A *b* **c** `d`\n\n- one\n- two\n\n1. x\n2. y\n\n| a | b |\n|---|--:|\n| 1 | `x | y` |\n\n> quote\n\nSee {{lesson 03-01}} and {{fact k distinct}}.', ctx);
  assert.deepEqual(errs, []);
  assert.match(html, /<h3 id="a-b-c-d">A <em>b<\/em> <strong>c<\/strong> <code>d<\/code><\/h3>/);
  assert.match(html, /<ul><li>one<\/li><li>two<\/li><\/ul><ol><li>x<\/li><li>y<\/li><\/ol>/);
  assert.match(html, /<td class="ar"><code>x \| y<\/code><\/td>/);
  assert.match(html, /<blockquote><p>quote<\/p><\/blockquote>/);
  assert.match(html, /class="lesson-ref" href="\/learn\/tla-plus\/03-meet-tlc\/01-one-command\/"/);
  const bad = [];
  render(':::math\nno src\n:::\n\n:::fold Write something before opening: q\n:::tlc src=x\n:::\n:::\n\n:::nope\n:::\n\n<b>raw</b>\n\n# h1\n\n{{lesson 99-99}}\n\n- a\n  - nested', { error: (m) => bad.push(m) });
  for (const want of [/needs src=/, /never nest/, /unknown directive :::nope/, /raw HTML/, /only ## to ####/, /unknown lesson/, /one level deep/]) assert.ok(bad.some((m) => want.test(m)), `${want} in ${bad.join(' | ')}`);
});

test('commit blocks parse choices, feedback, bands and flags', () => {
  const c = parseCommit('id: a\nkind: choice\nprompt: P?\nchoice: x | No. | misc=m1\nchoice: y | Yes. | correct\nfeedback: x | Because.', 1);
  assert.equal(c.choices.length, 2);
  assert.equal(c.choices[1].correct, true);
  assert.equal(c.choices[0].misc, 'm1');
  assert.equal(c.feedback.x, 'Because.');
  const n = parseCommit('id: b\nkind: number\nprompt: N?\nanswer: 16\nband: exact | Right.\nband: low   | Low. | misc=t', 1);
  assert.equal(n.answer, '16');
  assert.equal(n.bands.low.misc, 't');
  const { beats } = splitBeats('## RECALL\nx\n```text\n## not a beat\n```\n## COMMIT\ny');
  assert.deepEqual(beats.map((b) => b.name), ['RECALL', 'COMMIT']);
});

/* ---------------- lint ---------------- */

test('prose lint: banned words, framing, hand-typed numbers, lint-allow', () => {
  const r = new lint.Report();
  lint.lintProse('f.md', 'This simply works.\n\nTLC proves it.\n\nTLC does not prove it, and nothing here proves it either.\n\nThe trace has 7 states.\n\nWith Small = 3 the jug holds 3 cups across all states.\n\n<!-- lint-allow: number reason=test -->\nThe dial has 4 states.\n\nJust enough set theory.', 1, r);
  const msgs = r.errors.map((e) => `${e.line} ${e.msg}`);
  assert.ok(msgs.some((m) => /^1 banned word "simply"/.test(m)), msgs.join('\n'));
  assert.ok(msgs.some((m) => /^3 framing word "proves"/.test(m)), msgs.join('\n'));
  assert.ok(!msgs.some((m) => /^5 /.test(m)), 'negated framing is allowed');
  assert.ok(msgs.some((m) => /^7 hand-typed number "7"/.test(m)), msgs.join('\n'));
  assert.ok(!msgs.some((m) => /^9 /.test(m)), 'a named constant is allowed');
  assert.ok(!msgs.some((m) => /^12 /.test(m)), 'lint-allow covers the next paragraph');
  assert.equal(r.errors.length, 3, msgs.join('\n'));
});

test('html lint: CSP and asset-path rules', () => {
  const r = new lint.Report();
  lint.lintHtml('p', '<script>x()</script><style>a{}</style><a onclick="x()" href="/other/">x</a><p style="color:red"></p><img src="https://cdn.example/x.png"><script src="/learn/tla-plus/assets/ok.js"></script>', r);
  const m = r.errors.map((e) => e.msg).join('\n');
  for (const want of [/inline <script>/, /inline <style>/, /event handler/, /inline style attribute/, /external URL in src/, /root-absolute href outside/]) assert.match(m, want);
  assert.equal(r.errors.length, 6, m);
  const j = new lint.Report();
  lint.lintJs('x.js', 'el.innerHTML = s; eval(s); localStorage.clear(); el.style.width = "3px";', j);
  assert.equal(j.errors.length, 3, j.errors.map((e) => e.msg).join('\n'));
});

test('tokens: contrast and accent hue distance', () => {
  const cfg = JSON.parse(readFileSync(join(SITE, 'course.json'), 'utf8'));
  const r = new lint.Report();
  const t = lint.checkTokens(readFileSync(join(SITE, 'assets', 'course.css'), 'utf8'), cfg, r);
  assert.deepEqual(r.errors, []);
  assert.ok(t.pairs.every((p) => p.ratio >= 4.5));
  assert.ok(t.hue.every((h) => h.dist >= 35));
});

/* ---------------- whole build ---------------- */

function buildFixture(mutate) {
  const dir = mkdtempSync(join(tmpdir(), 'tla-site-'));
  cpSync(join(SITE, 'test-fixtures', 'course'), join(dir, 'course'), { recursive: true });
  if (mutate) mutate(join(dir, 'course'));
  const r = spawnSync(process.execPath, [join(SITE, 'build.mjs'), '--root', join(dir, 'course'), '--out', join(dir, 'dist')], { encoding: 'utf8' });
  return { ...r, dir };
}
const L1 = 'chapters/98-fixture-every-directive/lessons/01-every-directive.md';
const edit = (root, f, fn) => writeFileSync(join(root, f), fn(readFileSync(join(root, f), 'utf8')));

test('build: the fixture builds with zero lint errors and the expected files', () => {
  const r = buildFixture();
  assert.equal(r.status, 0, r.stdout + r.stderr);
  assert.match(r.stdout, /lint: 0 errors/);
  const d = join(r.dir, 'dist');
  for (const f of ['_headers', '_redirects', 'learn/tla-plus/index.html', 'learn/tla-plus/sitemap.xml', 'learn/tla-plus/404.html', 'learn/tla-plus/progress/index.html',
    'learn/tla-plus/reference/index.html', 'learn/tla-plus/98-fixture-every-directive/01-every-directive/index.html', 'learn/tla-plus/assets/labs/tla-value.js',
    'learn/tla-plus/assets/data/trace-theater/98-fixture-every-directive/specs/TeaTimer.json']) assert.ok(existsSync(join(d, f)), f);
  const html = readFileSync(join(d, 'learn/tla-plus/98-fixture-every-directive/01-every-directive/index.html'), 'utf8');
  const facts = JSON.parse(readFileSync(join(SITE, 'test-fixtures/course/generated/facts.json'), 'utf8'))['98-fixture-every-directive/specs/TeaTimer'];
  assert.match(html, new RegExp(`data-answer="${facts.distinct}"`));
  assert.match(html, new RegExp(`The trace has <span class="fact"[^>]*>${facts.trace_states}</span> states`));
  for (const cls of ['class="reveal"', 'class="fold"', 'callout math', 'callout tlc', 'callout dns', 'callout lying', 'callout buy', 'class="lab ', 'class="ex"', 'class="out"', 'class="trace-list"', 'class="lesson-ref"', 'class="repolink"', 'data-symbols-toggle']) assert.ok(html.includes(cls), cls);
  assert.match(readFileSync(join(d, '_headers'), 'utf8'), /script-src 'self'; style-src 'self'/);
  // Lab pages load the lab stylesheet and their module; the worker's parser ships with a browser import path.
  assert.match(html, /<link rel="stylesheet" href="\/learn\/tla-plus\/assets\/labs\/labs\.css">/);
  assert.match(html, /data-module="\/learn\/tla-plus\/assets\/labs\/trace-theater\.js"/);
  const tp = readFileSync(join(d, 'learn/tla-plus/assets/labs/trace-parse.js'), 'utf8');
  assert.match(tp, /from '\.\/tla-value\.js'/);
  assert.ok(existsSync(join(d, 'learn/tla-plus/assets/labs/trace-worker.js')));
  assert.ok(!readFileSync(join(d, 'learn/tla-plus/index.html'), 'utf8').includes('labs.css'), 'pages without a lab skip the lab stylesheet');
  rmSync(r.dir, { recursive: true, force: true });
});

test('build: broken lessons fail with precise errors', () => {
  const r = buildFixture((root) => {
    edit(root, L1, (s) => s
      .replace('{{fact 98-fixture-every-directive/specs/TeaTimer trace_states}}', '{{fact no/such/key trace_states}}')
      .replace(':::reveal b', ':::reveal q')
      .replace('A few things to notice', 'A few things to obviously notice')
      .replace('track: essentials', 'track: core')
      .replace("caption=\"What you're looking at:", 'caption="Look:'));
  });
  assert.equal(r.status, 1);
  for (const want of [/unknown fact key "no\/such\/key"/, /commit "b" has no :::reveal b/, /:::reveal q has no matching commit/, /banned word "obviously"/, /track should be essentials/, /caption must start with/]) assert.match(r.stdout, want);
  rmSync(r.dir, { recursive: true, force: true });
});
