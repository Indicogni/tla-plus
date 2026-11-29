#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Static site builder for "Every Possible Future: Hands-On Mastery of TLA+".
// Node 20+, zero npm dependencies (AUTHORING.md §9).
//
//   node site/build.mjs                    build the course repository into dist/
//   node site/build.mjs --root <dir>       build another repo-shaped tree (test fixtures)
//   node site/build.mjs --out <dir>        write somewhere other than <repo>/dist
//
// Output: <out>/learn/tla-plus/** (asset paths equal request paths), plus
// <out>/_headers and <out>/_redirects. Exit code 1 on any lint error.

import { readFileSync, writeFileSync, mkdirSync, existsSync, readdirSync, statSync, rmSync, copyFileSync } from 'node:fs';
import { join, dirname, relative, resolve, basename, posix } from 'node:path';
import { fileURLToPath } from 'node:url';
import { parseFrontMatter, render, splitBeats, escapeHtml, slugify, renderInline, BEATS } from './lib/md.mjs';
import { highlightTla, OPERATORS } from './lib/tla-highlight.mjs';
import { renderStatic, renderModelStatic, checkBudget } from './lib/labgen.mjs';
import { formatTlcJson, formatValue } from './lib/tla-value.mjs';
import * as lint from './lib/lint.mjs';

const SITE = dirname(fileURLToPath(import.meta.url));
const REPO = resolve(SITE, '..');

/* ------------------------------------------------------------------ */
/* Arguments and configuration                                         */
/* ------------------------------------------------------------------ */

const args = process.argv.slice(2);
const arg = (name, dflt) => { const k = args.indexOf(`--${name}`); return k >= 0 ? args[k + 1] : dflt; };
const ROOT = resolve(arg('root', REPO));
const OUT = resolve(arg('out', join(REPO, 'dist')));
const QUIET = args.includes('--quiet');

const report = new lint.Report();
const rel = (p) => relative(ROOT, p).split('\\').join('/');
const readJson = (p) => JSON.parse(readFileSync(p, 'utf8'));
const siteFile = (name) => (existsSync(join(ROOT, 'site', name)) ? join(ROOT, 'site', name) : join(SITE, name));

const cfg = readJson(siteFile('course.json'));
const BASE = cfg.base;
const ORIGIN = cfg.origin;
const DIST = join(OUT, BASE.replace(/^\/|\/$/g, ''));
const misconceptions = readJson(siteFile('misconceptions.json'));
const MISC = new Set([...misconceptions.course.flatMap((m) => [m.id, m.tag]), ...misconceptions.local.map((m) => m.tag), ...cfg.ai_tags]);
const LABS = new Map(cfg.labs.map((l) => [l.id, l]));
const PART = new Map(cfg.parts.map((p) => [p.id, p]));

/* ------------------------------------------------------------------ */
/* Generated data: facts, outputs, traces                              */
/* ------------------------------------------------------------------ */

const FACT_FIELDS = ['verdict', 'violated', 'distinct', 'generated', 'depth', 'trace_states', 'trace_steps'];

function loadFacts() {
  const p = join(ROOT, 'generated', 'facts.json');
  if (!existsSync(p)) return {};
  const j = readJson(p);
  const src = j && typeof j.facts === 'object' && !Array.isArray(j.facts) ? j.facts : j;
  return Object.fromEntries(Object.entries(src).filter(([, v]) => v && typeof v === 'object' && FACT_FIELDS.some((f) => f in v)));
}
const FACTS = loadFacts();
const nf = new Intl.NumberFormat('en-US');

function factValue(key, field, where, opts = {}) {
  if (!FACT_FIELDS.includes(field)) { report.error(where.file, where.line, `unknown fact field "${field}" (${FACT_FIELDS.join(', ')})`); return null; }
  const f = FACTS[key];
  if (!f) { report.error(where.file, where.line, `unknown fact key "${key}" (not in generated/facts.json)`); return null; }
  const v = f[field];
  if (v === null || v === undefined) { report.error(where.file, where.line, `fact ${key} has no ${field}`); return null; }
  return typeof v === 'number' && !opts.raw ? nf.format(v) : String(v);
}

function readOutput(key, where) {
  const p = join(ROOT, 'generated', 'out', `${key}.txt`);
  if (!existsSync(p)) { report.error(where.file, where.line, `unknown output key "${key}" (generated/out/${key}.txt is missing)`); return null; }
  return readFileSync(p, 'utf8').replace(/\s+$/, '');
}

function renderOutput(key, where, expected) {
  const text = readOutput(key, where);
  if (text === null) return '';
  return `<figure class="out"><figcaption><span class="lbl">${expected ? 'Expected output' : 'Output'}</span> <code class="path">${escapeHtml(key)}</code>` +
    `<button type="button" class="copy" hidden>Copy</button></figcaption><pre tabindex="0" data-ascii="${escapeHtml(text)}"><code>${escapeHtml(text)}</code></pre></figure>`;
}

function renderTrace(key, where) {
  const p = join(ROOT, 'generated', 'traces', `${key}.json`);
  if (!existsSync(p)) { report.error(where.file, where.line, `unknown trace key "${key}" (generated/traces/${key}.json is missing)`); return ''; }
  const j = readJson(p);
  if (j.v === 1 && Array.isArray(j.states)) return renderEngineTrace(j);
  if (j.states && j.trace) { const r = renderStatic(j); return r.trace; }
  const cx = j.counterexample;
  if (!cx || !Array.isArray(cx.state)) { report.error(where.file, where.line, `trace ${key} is not a -dumpTrace json counterexample`); return ''; }
  const items = [];
  let prev = null;
  cx.state.forEach(([idx, st], k) => {
    const act = k === 0 ? null : cx.action[k - 1]?.[1];
    const label = act ? act.name + (act.parameters?.length ? `(${act.parameters.map((x) => formatTlcJson(act.context?.[x])).join(', ')})` : '') : 'Initial state';
    const keys = (j.vars || Object.keys(st)).filter((v) => k === 0 || formatTlcJson(prev[v]) !== formatTlcJson(st[v]));
    const vals = keys.map((v) => `<span class="tv"><span class="tk">${escapeHtml(v)}</span> ${k ? `${escapeHtml(formatTlcJson(prev[v]))} <span aria-hidden="true">→</span><span class="vh">becomes</span> ` : '= '}${escapeHtml(formatTlcJson(st[v]))}</span>`).join(' ');
    items.push(`<li><span class="ts">State ${idx}</span> <span class="ta">${escapeHtml(label)}</span> ${vals || '<span class="tv muted">no variable changed (stuttering)</span>'}</li>`);
    prev = st;
  });
  const last = cx.action?.[cx.action.length - 1];
  if (last && last[2][0] <= last[0][0]) {
    items.push(`<li class="loop"><span class="ts">Loop</span> ${last[2][0] === last[0][0] ? 'stutters forever in' : 'back to'} state ${last[2][0]}</li>`);
  }
  return `<ol class="trace-list">${items.join('')}</ol>`;
}

/** generated/traces/<key>.json as `./tla facts` writes it: { v: 1, vars, states: [{ n, action, v, text }], loopTo, loopAction, stutter }. */
function renderEngineTrace(j) {
  const show = (st, name) => (st.text && name in st.text ? String(st.text[name]) : (() => { try { return formatValue(st.v[name]); } catch { return JSON.stringify(st.v[name]); } })());
  let prev = null;
  const items = j.states.map((st, k) => {
    const names = j.vars?.length ? j.vars : Object.keys(st.v || st.text || {});
    const keys = names.filter((n) => k === 0 || show(prev, n) !== show(st, n));
    const vals = keys.map((n) => `<span class="tv"><span class="tk">${escapeHtml(n)}</span> ${k ? `${escapeHtml(show(prev, n))} <span aria-hidden="true">→</span><span class="vh">becomes</span> ` : '= '}${escapeHtml(show(st, n))}</span>`).join(' ');
    prev = st;
    const act = k === 0 ? 'Initial state' : String(st.action || '').replace(/\s+line \d+.*$/, '');
    return `<li><span class="ts">State ${st.n ?? k + 1}</span> <span class="ta">${escapeHtml(act)}</span> ${vals || '<span class="tv muted">no variable changed (stuttering)</span>'}</li>`;
  });
  if (j.stutter) items.push(`<li class="loop"><span class="ts">Loop</span> stutters forever in state ${j.states[j.states.length - 1]?.n ?? j.states.length}</li>`);
  else if (j.loopTo !== null && j.loopTo !== undefined) items.push(`<li class="loop"><span class="ts">Loop</span> ${j.loopAction ? `<span class="ta">${escapeHtml(j.loopAction)}</span> ` : ''}back to state ${j.loopTo}</li>`);
  return `<ol class="trace-list">${items.join('')}</ol>`;
}

/* ------------------------------------------------------------------ */
/* Content discovery                                                   */
/* ------------------------------------------------------------------ */

const ls = (p) => (existsSync(p) ? readdirSync(p).sort() : []);
const isDir = (p) => existsSync(p) && statSync(p).isDirectory();
const url = (...parts) => BASE + parts.filter(Boolean).join('/') + '/';

const chapters = [];
for (const dir of ls(join(ROOT, 'chapters')).filter((d) => isDir(join(ROOT, 'chapters', d)))) {
  const meta = cfg.chapters.find((c) => c.dir === dir);
  const file = `chapters/${dir}/README.md`;
  if (!meta) { report.error(`chapters/${dir}`, 0, 'chapter folder is not one of the curriculum folders (§4.2)'); continue; }
  if (!existsSync(join(ROOT, file))) { report.error(file, 0, 'chapter README.md is missing'); continue; }
  const fm = parseFrontMatter(readFileSync(join(ROOT, file), 'utf8'));
  fm.errors.forEach((e) => report.error(file, e.line, e.msg));
  if (!fm.data) { report.error(file, 1, 'chapter README needs front matter'); continue; }
  lint.lintChapterFrontMatter(fm.data, file, meta, report);
  chapters.push({ ...meta, file, fm: fm.data, body: fm.body, bodyLine: fm.bodyLine, href: url(dir), lessons: [], exercises: [], hints: new Map() });
}

const lessons = [];
for (const ch of chapters) {
  // HINTS.md -> "### id hint N" and "### NN-LL check your explanation"
  const hp = join(ROOT, 'chapters', ch.dir, 'HINTS.md');
  if (existsSync(hp)) {
    const text = readFileSync(hp, 'utf8').replace(/\r\n?/g, '\n');
    const lines = text.split('\n');
    let cur = null;
    lines.forEach((l, k) => {
      const m = /^###\s+(.+?)\s*$/.exec(l);
      if (m) { cur = { title: m[1], line: k + 2, lines: [] }; ch.hints.set(m[1], cur); return; }
      if (/^#{1,2}\s/.test(l)) { cur = null; return; }
      if (cur) cur.lines.push(l);
    });
  }
  for (const f of ls(join(ROOT, 'chapters', ch.dir, 'lessons')).filter((x) => /^\d\d-[a-z0-9-]+\.md$/.test(x))) {
    const file = `chapters/${ch.dir}/lessons/${f}`;
    const src = readFileSync(join(ROOT, file), 'utf8');
    const fm = parseFrontMatter(src);
    fm.errors.forEach((e) => report.error(file, e.line, e.msg));
    if (!fm.data) { report.error(file, 1, 'lesson needs front matter'); continue; }
    const id = `${ch.n}-${f.slice(0, 2)}`;
    lint.lintLessonFrontMatter(fm.data, file, id, cfg, report);
    const slug = f.replace(/\.md$/, '');
    const L = { id, file, ch, slug, fm: fm.data, title: String(fm.data.title || id), body: fm.body, bodyLine: fm.bodyLine, href: url(ch.dir, slug), cards: [] };
    L.split = splitBeats(L.body, L.bodyLine);
    // Cards first (pass 1), so RECALL can show cards from any lesson.
    const cardsBeat = L.split.beats.find((b) => b.name === 'CARDS');
    if (cardsBeat) {
      const col = {};
      render(cardsBeat.text, { file, line0: cardsBeat.line + 1, collect: col, error: () => {} });
      L.cards = col.cards || [];
    }
    ch.lessons.push(L);
    lessons.push(L);
  }
  for (const d of ls(join(ROOT, 'chapters', ch.dir, 'exercises')).filter((x) => isDir(join(ROOT, 'chapters', ch.dir, 'exercises', x)))) {
    const m = /^(\d\d)-ex(\d+)-[a-z0-9-]+$/.exec(d) || /^(mx)-[a-z0-9-]+$/.exec(d);
    const path = `chapters/${ch.dir}/exercises/${d}`;
    if (!m) { report.error(path, 0, 'exercise folder must be LL-exK-slug or mx-slug (§7.1)'); continue; }
    const id = m[1] === 'mx' ? `${ch.n}-mx` : `${ch.n}-${m[1]}-ex${m[2]}`;
    const file = `${path}/README.md`;
    if (!existsSync(join(ROOT, file))) { report.error(file, 0, 'exercise README.md is missing'); continue; }
    const fm = parseFrontMatter(readFileSync(join(ROOT, file), 'utf8'));
    fm.errors.forEach((e) => report.error(file, e.line, e.msg));
    if (!fm.data) { report.error(file, 1, 'exercise README needs front matter'); continue; }
    lint.lintExerciseFrontMatter(fm.data, file, id, cfg, report);
    if (!/(^|\n)Done when: `\.\/tla check [^`]+` prints "[^"]+"\.?\s*$/.test(fm.body.trimEnd())) report.error(file, 0, 'exercise README must end with: Done when: `./tla check <id>` prints "<goal line>".');
    ch.exercises.push({ id, dir: d, path, file, fm: fm.data, body: fm.body, bodyLine: fm.bodyLine });
  }
}
const lessonById = new Map(lessons.map((l) => [l.id, l]));
const cardById = new Map(lessons.flatMap((l) => l.cards.map((c) => [c.id, { ...c, lesson: l }])));

/* ------------------------------------------------------------------ */
/* Repository helpers                                                  */
/* ------------------------------------------------------------------ */

let tlaCache = null;
function tlaFiles() {
  if (tlaCache) return tlaCache;
  tlaCache = [];
  const walk = (d) => {
    for (const e of ls(d)) {
      if (['node_modules', 'dist', '.git', '.tools', '.tla-out'].includes(e) && d === ROOT) continue;
      if (e === 'test-fixtures') continue; // fixture specs never satisfy a real lesson's fragment check
      const p = join(d, e);
      if (isDir(p)) walk(p); else if (e.endsWith('.tla')) tlaCache.push({ path: rel(p), text: readFileSync(p, 'utf8') });
    }
  };
  walk(ROOT);
  return tlaCache;
}
const exists = (p) => { const a = resolve(ROOT, p); return a.startsWith(ROOT) && existsSync(a); };
const readRepo = (p) => readFileSync(resolve(ROOT, p), 'utf8');

function resolveLink(href, fromFile, opts = {}) {
  const [path, frag] = href.split('#');
  const base = opts.root ? '' : posix.dirname(fromFile || '');
  const p = posix.normalize(posix.join(base, path)).replace(/\/$/, '');
  if (p.startsWith('..')) return { repo: p, exists: false };
  let m = /^chapters\/([^/]+)\/lessons\/(\d\d-[a-z0-9-]+)\.md$/.exec(p);
  if (m) { const l = lessons.find((x) => x.ch.dir === m[1] && x.slug === m[2]); if (l) return { href: l.href + (frag ? '#' + frag : '') }; }
  m = /^chapters\/([^/]+)(\/README\.md)?$/.exec(p);
  if (m) { const c = chapters.find((x) => x.dir === m[1]); if (c) return { href: c.href + (frag ? '#' + frag : '') }; }
  m = /^chapters\/([^/]+)\/exercises\/([^/]+)(\/README\.md)?$/.exec(p);
  if (m) {
    const c = chapters.find((x) => x.dir === m[1]);
    const ex = c?.exercises.find((x) => x.dir === m[2]);
    const l = ex && lessonById.get(String(ex.fm.lesson));
    if (l) return { href: `${l.href}#${ex.id}` };
  }
  if (p === 'START.md') return { href: url('start') };
  return { repo: p, exists: exists(p) };
}

/* ------------------------------------------------------------------ */
/* Templates                                                           */
/* ------------------------------------------------------------------ */

const LAYOUT = readFileSync(join(SITE, 'templates', 'layout.html'), 'utf8');
const pages = []; // { path, html }

function page({ path, title, description, main, bodyClass = '', strip = '', head = '' }) {
  const canonical = ORIGIN + path;
  const html = LAYOUT
    .replace(/\{\{(\w+)\}\}/g, (all, k) => ({
      title: escapeHtml(title),
      description: escapeHtml(description || cfg.blurb),
      canonical: escapeHtml(canonical),
      bodyClass: escapeHtml(bodyClass),
      base: BASE,
      strip,
      head,
      main,
      year: String(cfg.year),
      publisher: escapeHtml(cfg.publisher),
      contact: escapeHtml(cfg.contact),
      courseTitle: escapeHtml(cfg.title),
    }[k] ?? all))
    // Mark the header link of the page being built (only the nav's own links carry no attributes).
    .replace(/(<nav class="nav"[^>]*>)([\s\S]*?)(<\/nav>)/, (all, open, links, close) => open + links.replace(`<a href="${path}">`, `<a href="${path}" aria-current="page">`) + close);
  pages.push({ path, html });
}

const fmtMinutes = (m) => {
  if (m < 60) return `${m} min`;
  const h = Math.floor(m / 60), r = m % 60;
  return r ? `${h} h ${r} min` : `${h} h`;
};
const about = (m) => (m < 90 ? fmtMinutes(m) : `about ${Math.round(m / 30) / 2} h`.replace('.5 h', '½ h'));
const labName = (id) => LABS.get(id)?.name || id;

/* ------------------------------------------------------------------ */
/* Lesson pages                                                        */
/* ------------------------------------------------------------------ */

const BEAT_ID = (n) => n.toLowerCase().replace(/\s+/g, '-');
const labCopies = new Map(); // dist path -> source path
let labCounter = 0;

function findLabData(lab, model) {
  const dir = join(ROOT, 'labs', 'data', lab);
  const exact = join(dir, `${model}.json`);
  const variants = ls(dirname(join(dir, model))).filter((f) => f.startsWith(basename(model) + '.') && f.endsWith('.json'))
    .map((f) => join(dirname(join(dir, model)), f));
  const files = [...(existsSync(exact) ? [exact] : []), ...variants.filter((v) => v !== exact)];
  if (files.length) return { tier: 'A', files };
  const b = join(ROOT, 'labs', 'models', lab, `${model}.json`);
  if (existsSync(b)) return { tier: 'B', files: [b] };
  return null;
}

function renderLab(L, id, kv, line) {
  const where = { file: L.file, line };
  if (!LABS.has(id)) { report.error(L.file, line, `unknown lab "${id}"`); return ''; }
  const model = kv.model;
  if (!model) { report.error(L.file, line, ':::lab needs model=<key>'); return ''; }
  const found = findLabData(id, model);
  if (!found) { report.error(where.file, line, `no lab data for ${id} model=${model} (labs/data/${id}/${model}.json or labs/models/${id}/${model}.json)`); return ''; }
  const n = ++labCounter;
  const srcs = found.files.map((f) => {
    const sub = relative(join(ROOT, 'labs'), f).split('\\').join('/');
    const target = `assets/${sub.replace(/^models\//, 'models/')}`;
    labCopies.set(target, f);
    return BASE + target;
  });
  const data = readJson(found.files[0]);
  let stat = '';
  let text = '';
  if (found.tier === 'A') {
    if (!Array.isArray(data.states) || !Array.isArray(data.edges)) { report.error(rel(found.files[0]), 0, 'lab data does not follow the §7.11 schema'); return ''; }
    const { problems } = checkBudget(data);
    problems.forEach((p) => report.error(rel(found.files[0]), 0, p));
    const r = renderStatic(data, { uid: String(n) });
    stat = `${r.verdict}${r.svg}`;
    text = `${r.trace ? `<div class="lab-trace"><p class="lbl">Trace</p>${r.trace}</div>` : ''}<details class="lab-text"><summary>Text view: every state and step</summary>${r.table}</details>`;
  } else {
    // Without JavaScript (§9.6): the graph the builder computes, as a static SVG and a table. It is
    // folded, because the lesson asks the learner to build and count it first.
    const r = renderModelStatic(data, { uid: String(n) });
    if (!r.svg) report.error(rel(found.files[0]), 0, 'builder model does not compile, so it has no static view');
    stat = `<p class="lab-note">Builder model <code>${escapeHtml(model)}</code>. The interactive builder loads with JavaScript; without it, the graph it builds is below.</p>` +
      `<details class="lab-text"><summary>The graph the builder computes (open it after your prediction)</summary>${r.svg}</details>`;
    text = `<details class="lab-text"><summary>Text view: every state and step</summary>${r.table}</details>`;
  }
  const mod = existsSync(join(SITE, 'assets', 'labs', `${id}.js`)) ? ` data-module="${BASE}assets/labs/${id}.js"` : '';
  const cap = kv.caption || '';
  const capHtml = renderInline(cap.replace(/^What you['’]re looking at:\s*/, ''), { file: L.file, error: (m) => report.error(L.file, line, m) }, line);
  return `<figure class="lab lab-h-${LABS.get(id).height}" id="lab-${n}" data-lab="${escapeHtml(id)}" data-tier="${found.tier}" data-src="${escapeHtml(srcs[0])}"` +
    `${srcs.length > 1 ? ` data-variants="${escapeHtml(srcs.join(' '))}"` : ''}${mod} aria-labelledby="lab-${n}-cap">` +
    `<figcaption id="lab-${n}-cap"><span class="lbl">Lab · ${escapeHtml(labName(id))}</span><span class="cap"><strong>What you’re looking at:</strong> ${capHtml}</span></figcaption>` +
    `<div class="lab-stage"><div class="lab-static">${stat}</div></div>` +
    `<p class="lab-status" role="status" aria-live="polite"></p>` +
    `<p class="lab-note">This is a teaching view. Real checking happens with TLC on your machine.</p>${text}</figure>`;
}

function renderDoc(md, file, line0, opts = {}) {
  // Repository documents (READMEs, START.md): demote headings, drop the first h1,
  // turn images into links, and report subset problems as warnings.
  let src = md.replace(/\r\n?/g, '\n');
  // The title may sit below the SPDX comment, which keeps its place.
  if (opts.dropTitle !== false) src = src.replace(/^((?:\s*<!--[\s\S]*?-->)*)\s*#\s+.*\n/, '$1\n');
  src = src.replace(/^#\s+/gm, '## ').replace(/!\[([^\]]*)\]\(([^)]*)\)/g, '$1');
  return render(src, {
    file, line0, link: resolveLink, highlight: highlightTla,
    error: (m, l) => report.warn(file, l, m), warn: (m, l) => report.warn(file, l, m),
    lesson: (id) => lessonById.get(id) ? { href: lessonById.get(id).href, title: lessonById.get(id).title } : null,
    fact: (k, f, o) => factValue(k, f, { file, line: o?.line }, o),
    output: (k, o) => renderOutput(k, { file, line: o?.line }, o?.expected),
    trace: (k, o) => renderTrace(k, { file, line: o?.line }),
    idPrefix: opts.idPrefix || '',
  });
}

function hintBody(ch, title) {
  const h = ch.hints.get(title);
  if (!h) return null;
  return renderDoc(h.lines.join('\n'), `chapters/${ch.dir}/HINTS.md`, h.line, { dropTitle: false });
}

function renderExercises(L, line) {
  const exs = L.ch.exercises.filter((e) => String(e.fm.lesson) === L.id);
  if (!exs.length) { report.warn(L.file, line, ':::exercises found no exercise READMEs for this lesson'); return ''; }
  const tierName = (t) => ({ 'warm-up': 'Warm-up', core: 'Core', stretch: 'Stretch', review: 'Review', mixed: 'Mixed', gate: 'Gate', twin: 'Twin', ai: 'AI item' }[t] || t);
  const order = cfg.tiers;
  return `<div class="exercises">` + exs.sort((a, b) => order.indexOf(a.fm.tier) - order.indexOf(b.fm.tier) || a.id.localeCompare(b.id)).map((e) => {
    const body = e.body.replace(/\r\n?/g, '\n');
    const t = /^\s*#{1,4}\s+(.+)$/m.exec(body);
    const title = t ? t[1].trim() : e.id;
    const rest = t ? body.replace(t[0], '') : body;
    const html = renderDoc(rest.replace(/^#{1,3}\s/gm, '#### '), e.file, e.bodyLine, { dropTitle: false, idPrefix: `${e.id}-` });
    const hints = [1, 2, 3].map((k) => {
      const hb = hintBody(L.ch, `${e.id} hint ${k}`);
      if (!hb) { report.error(`chapters/${L.ch.dir}/HINTS.md`, 0, `missing "### ${e.id} hint ${k}"`); return ''; }
      return `<details class="hint" data-ex="${e.id}" data-level="${k}"><summary>Hint ${k}${k === 3 ? ' <span class="muted">(nearly the answer)</span>' : ''}</summary><div class="hint-body">${hb}</div></details>`;
    }).join('');
    const offClock = ['stretch', 'review', 'mixed'].includes(e.fm.tier);
    return `<article class="ex" id="${e.id}" data-ex="${e.id}">` +
      `<p class="ex-k"><span class="lid">${e.id}</span><span class="tier t-${escapeHtml(e.fm.tier)}">${escapeHtml(tierName(e.fm.tier))}</span><span>${e.fm.minutes} min${offClock ? ' · mastery path' : ''}</span></p>` +
      `<h3 class="ex-h">${renderInline(title, { file: e.file })}</h3><div class="ex-body">${html}</div>` +
      `<p class="ex-run"><code>./tla check ${e.id}</code><button type="button" class="copy" data-copy="./tla check ${e.id}" hidden>Copy</button></p>` +
      `<p class="ex-path"><span class="lbl">Repo</span> <code class="path">${escapeHtml(e.path)}/</code></p>` +
      `<div class="hints"><p class="lbl">Hints</p>${hints}</div>` +
      `<p class="ex-status" data-status-for="${e.id}"></p></article>`;
  }).join('') + `</div>`;
}

function renderCard(c, cls = '') {
  const ctx = { file: c.lesson.file, link: resolveLink, error: (m) => report.error(c.lesson.file, c.line, m) };
  return `<article class="card ${cls}" data-card="${escapeHtml(c.id)}"><p class="card-k"><span class="lid">${escapeHtml(c.id)}</span> from <a href="${c.lesson.href}">${escapeHtml(c.lesson.title)}</a></p>` +
    `<p class="card-q">${renderInline(c.q || '', ctx)}</p>` +
    `<details class="card-a"><summary>Show answer</summary><p>${renderInline(c.a || '', ctx)}</p></details></article>`;
}

function summaryLine(L, keys) {
  for (const k of keys) {
    const p = join(ROOT, 'generated', 'out', `${k}.txt`);
    if (existsSync(p)) {
      const line = readFileSync(p, 'utf8').split('\n').find((x) => /^model check:/.test(x));
      if (line) return line.trim();
    }
    const f = FACTS[k];
    if (f) {
      if (f.verdict === 'violation') return `invariant ${f.violated} violated; trace has ${f.trace_states} states (${f.trace_steps} steps); ${nf.format(f.distinct)} distinct states`;
      if (f.verdict === 'property') return `property ${f.violated} violated; ${nf.format(f.distinct)} distinct states`;
      if (f.verdict === 'pass') return `no violation found; ${nf.format(f.distinct)} distinct states, depth ${f.depth}`;
      return String(f.verdict);
    }
  }
  return null;
}

const BEAT_TITLE = { RECALL: 'Recall', COMMIT: 'Commit', LAB: 'Lab', REASON: 'Reason', 'IN YOUR EDITOR': 'In your editor', PRACTICE: 'Practice', 'EXPLAIN IT': 'Explain it', 'YOUR SYSTEM': 'Your system' };

// Checkpoints sit in the linear path: after the last lesson of their chapter, before the next chapter.
const checkpointAfter = (n) => cfg.checkpoints.find((cp) => cp.after === n && existsSync(join(ROOT, 'checkpoints', cp.dir, 'README.md')));
const cpLink = (dir, cp) => `<a class="${dir}" href="${url('checkpoints', cp.id)}"><span class="lbl">${dir === 'prev' ? 'Previous' : 'Next'}</span><span class="lid">${cp.id}</span> Checkpoint after chapter ${cp.after}</a>`;
const capstonesBuilt = () => cfg.capstones.some((c) => existsSync(join(ROOT, 'capstones', c, 'README.md')));

function buildLesson(L, k) {
  const perBeat = {};
  const used = new Set();
  const ctxBase = {
    file: L.file, lessonId: L.id, link: resolveLink, highlight: highlightTla,
    error: (m, l) => report.error(L.file, l, m), warn: (m, l) => report.warn(L.file, l, m),
    fact: (key, field, o) => { used.add(key); return factValue(key, field, { file: L.file, line: o?.line }, o); },
    output: (key, o) => { used.add(key); return renderOutput(key, { file: L.file, line: o?.line }, o?.expected); },
    trace: (key, o) => { used.add(key); return renderTrace(key, { file: L.file, line: o?.line }); },
    lesson: (id) => { const x = lessonById.get(id); return x ? { href: x.href, title: x.title } : null; },
    lab: (id, kv, line) => renderLab(L, id, kv, line),
    exercises: (line) => renderExercises(L, line),
  };
  const sections = [];
  for (const b of L.split.beats) {
    if (!BEATS.includes(b.name)) continue;
    const col = {};
    perBeat[b.name] = col;
    const html = render(b.text, { ...ctxBase, line0: b.line + 1, collect: col });
    if (b.name === 'CARDS') continue;
    let body = html;
    if (b.name === 'RECALL') {
      const ids = (Array.isArray(L.fm.recall) ? L.fm.recall : []).map(String);
      const cards = ids.map((id) => cardById.get(id)).filter(Boolean);
      for (const id of ids) if (!cardById.has(id)) report.warn(L.file, b.line, `recall card ${id} is not in any built lesson yet`);
      body += `<div class="recall" data-recall="${escapeHtml(ids.join(' '))}">${cards.map((c) => renderCard(c)).join('')}` +
        `${cards.length ? '' : '<p class="muted">No earlier cards yet.</p>'}</div><p class="skip-recall"><a href="#commit">Skip recall</a> <span class="muted">Recall is never required.</span></p>`;
    }
    if (b.name === 'EXPLAIN IT') {
      const chk = hintBody(L.ch, `${L.id} check your explanation`);
      if (chk) body += `<details class="fold check"><summary><span class="fold-k">After you write</span><span class="fold-q">Check your explanation</span></summary><div class="fold-body">${chk}</div></details>`;
      else report.warn(`chapters/${L.ch.dir}/HINTS.md`, 0, `missing "### ${L.id} check your explanation"`);
    }
    const n = String(BEATS.indexOf(b.name)).padStart(2, '0');
    const id = BEAT_ID(b.name);
    sections.push({ id, name: b.name, html: `<section class="sec beat" id="${id}" aria-labelledby="h-${id}"><h2 class="label" id="h-${id}"><span class="n">${n}</span>${BEAT_TITLE[b.name]}</h2><div class="body">${body}</div></section>` });
  }
  const directives = Object.values(perBeat).flatMap((c) => c.directives || []);
  const isMC = used.size > 0 || (L.fm.lab_model && FACTS[L.fm.lab_model] !== undefined) || directives.some((d) => d.name === 'expected');
  lint.lintLesson({
    file: L.file, id: L.id, fm: L.fm, cfg, pre: L.split.pre, beats: L.split.beats, perBeat, misc: MISC,
    tlaFiles, exists, readRepo, isModelChecking: isMC,
  }, report);
  const allows = Object.values(perBeat).flatMap((c) => c.allows || []);
  lint.lintProse(L.file, L.body.replace(/^```card[\s\S]*?^```/gm, ''), L.bodyLine, report, allows);

  // Strip: repo path, command, expected summary line.
  const keys = [...new Set([...directives.filter((d) => d.name === 'expected').map((d) => d.args.pos[0]), ...used, L.fm.lab_model].filter(Boolean))];
  const sum = summaryLine(L, keys);
  const cmd = `./tla check ${L.id}`;
  const strip = `<aside class="strip" aria-label="Repository"><div class="strip-in"><div class="strip-row">` +
    `<span class="lbl">Repo</span><code class="path">chapters/${escapeHtml(L.ch.dir)}/</code>` +
    `<span class="cmd"><code>${cmd}</code><button type="button" class="copy" data-copy="${cmd}" hidden>Copy</button></span>` +
    `${sum ? `<span class="exp"><span class="lbl">Expect</span><code>${escapeHtml(sum)}</code></span>` : ''}` +
    `</div><button type="button" class="strip-toggle" aria-expanded="true" hidden>Hide</button></div></aside>`;

  const prev = lessons[k - 1], next = lessons[k + 1];
  const ess = L.fm.track === 'essentials';
  const toc = sections.map((s) => `<a href="#${s.id}">${BEAT_TITLE[s.name]}</a>`).join('');
  const head = `<header class="sec hero-l"><p class="label"><span class="lid">${L.id}</span></p><div>` +
    `<p class="kicker"><a href="${L.ch.href}">Chapter ${L.ch.n} · ${escapeHtml(L.ch.title)}</a></p>` +
    `<h1>${escapeHtml(L.title)}</h1><ul class="meta"><li>${L.fm.minutes} min core</li>` +
    `<li>${ess ? '<span class="trk"><span aria-hidden="true">◆</span> Essentials track</span>' : 'Core track'}</li>` +
    `${L.fm.lab && L.fm.lab !== 'none' ? `<li>Lab: ${escapeHtml(labName(L.fm.lab))}</li>` : ''}` +
    `${'milestone' in L.fm ? `<li>Milestone ${L.fm.milestone}</li>` : ''}` +
    `<li>Skills: ${(L.fm.skills || []).map(escapeHtml).join(', ')}</li></ul>` +
    `<nav class="toc" aria-label="Lesson beats">${toc}</nav></div></header>`;
  const end = `<section class="sec end" aria-label="Next steps"><p class="label">Done?</p><div class="body">` +
    `<p class="done-row"><button type="button" class="btn primary mark-done" data-lesson="${L.id}" hidden>Mark lesson done</button><span class="done-state muted" aria-live="polite"></span></p>` +
    `<nav class="pn" aria-label="Previous and next">` +
    `${prev && prev.ch !== L.ch && checkpointAfter(prev.ch.n) ? cpLink('prev', checkpointAfter(prev.ch.n)) : prev ? `<a class="prev" href="${prev.href}"><span class="lbl">Previous</span><span class="lid">${prev.id}</span> ${escapeHtml(prev.title)}</a>` : '<span></span>'}` +
    `${(!next || next.ch !== L.ch) && checkpointAfter(L.ch.n) ? cpLink('next', checkpointAfter(L.ch.n)) : next ? `<a class="next" href="${next.href}"><span class="lbl">Next</span><span class="lid">${next.id}</span> ${escapeHtml(next.title)}</a>` : capstonesBuilt() ? `<a class="next" href="${url('capstone')}"><span class="lbl">Next</span>The capstones</a>` : `<a class="next" href="${BASE}"><span class="lbl">Next</span>Back to the course map</a>`}` +
    `</nav></div></section>`;
  page({
    path: L.href,
    title: `${L.title} · ${L.id} · ${cfg.short}`,
    description: `Lesson ${L.id} of ${cfg.title}: ${L.title}. Chapter ${L.ch.n}, ${L.ch.title}.`,
    bodyClass: 'is-lesson',
    strip,
    // Lab styles load only where a lab is embedded (course.css stays under its budget).
    head: directives.some((d) => d.name === 'lab') ? `<link rel="stylesheet" href="${BASE}assets/labs/labs.css">\n` : '',
    main: `<article class="lesson" data-lesson="${L.id}">${head}${sections.map((s) => s.html).join('')}${end}</article>`,
  });
}

/* ------------------------------------------------------------------ */
/* Course-level pages                                                  */
/* ------------------------------------------------------------------ */

const minutesOf = (ls2) => ls2.reduce((n, l) => n + (Number.isInteger(l.fm.minutes) ? l.fm.minutes : 0), 0);
const MASTERY_TIERS = ['stretch', 'review', 'mixed', 'gate', 'twin', 'ai'];
const exMinutes = (chs, tiers) => chs.reduce((n, c) => n + c.exercises.filter((e) => tiers.includes(e.fm.tier)).reduce((m, e) => m + (e.fm.minutes || 0), 0), 0);

function lessonRow(l) {
  const ess = l.fm.track === 'essentials';
  return `<li data-lesson="${l.id}"><a href="${l.href}"><span class="lid">${l.id}</span><span class="lt">${escapeHtml(l.title)}</span>` +
    `<span class="lm">${ess ? '<span class="trk" title="Essentials track"><span aria-hidden="true">◆</span><span class="vh">Essentials</span></span> ' : ''}${l.fm.minutes} min</span>` +
    `<span class="ld" data-done-for="${l.id}"></span></a></li>`;
}

function buildIndex() {
  const ess = lessons.filter((l) => l.fm.track === 'essentials');
  const core = minutesOf(lessons);
  const mastery = core + exMinutes(chapters, MASTERY_TIERS);
  const stats = `<dl class="stats"><div><dt>Chapters</dt><dd>${chapters.length}</dd></div><div><dt>Lessons</dt><dd>${lessons.length}</dd></div>` +
    `<div><dt>Essentials track</dt><dd>${lessons.length ? about(minutesOf(ess)) : '—'}</dd></div><div><dt>Core path</dt><dd>${lessons.length ? about(core) : '—'}</dd></div></dl>`;
  const first = lessons[0];
  const resume = `<div class="resume" data-resume><p class="lbl">Where you are</p><p class="resume-line">${first ? `Start with <a href="${first.href}"><span class="lid">${first.id}</span> ${escapeHtml(first.title)}</a>.` : 'The first lessons are being written.'}</p>` +
    `<p class="muted small">Progress stays in this browser. Nothing is sent anywhere. <a href="${url('start')}">Set up TLC</a> before chapter 00 asks you to run it.</p></div>`;
  let parts = '';
  for (const p of cfg.parts) {
    const chs = chapters.filter((c) => c.part === p.id);
    if (!chs.length) continue;
    const rows = chs.map((c) => {
      const cps = cfg.checkpoints.filter((cp) => cp.after === c.n && existsSync(join(ROOT, 'checkpoints', cp.dir, 'README.md')));
      return `<li class="ch" data-lessons="${c.lessons.map((l) => l.id).join(' ')}"><div class="ch-row"><span class="num">${c.n}</span><div class="main">` +
        `<h3><a href="${c.href}">${escapeHtml(c.title)}</a></h3><ol class="lessons">${c.lessons.map(lessonRow).join('')}</ol></div>` +
        `<ul class="facts"><li>${c.lessons.length} lessons</li><li>${fmtMinutes(minutesOf(c.lessons))} core</li>${c.fm.gate === 'true' ? '<li>gate</li>' : ''}<li class="prog" data-prog></li></ul></div></li>` +
        cps.map((cp) => `<li class="cp"><a href="${url('checkpoints', cp.id)}"><span class="num">${cp.id}</span><span>Checkpoint after chapter ${cp.after}</span></a></li>`).join('');
    }).join('');
    parts += `<section class="sec part"><h2 class="label">Part ${p.id}<span class="sub">${escapeHtml(p.title)}</span></h2><ol class="chapters">${rows}</ol></section>`;
  }
  if (!parts) parts = `<section class="sec"><h2 class="label">Chapters</h2><div class="body"><p>No chapters are built yet.</p></div></section>`;
  const legend = `<section class="sec"><h2 class="label">Two tracks</h2><div class="body"><p><span class="trk"><span aria-hidden="true">◆</span> Essentials</span> marks the lessons of the shorter track, which ends in a small capstone: spec one thing from your work. ` +
    `Everything together is the mastery track. Every time shown here is the sum of the lessons’ own estimates.</p>` +
    `<p class="muted small">Mastery path, counting the lessons, practice beyond the core, gates, reviews and AI items: ${lessons.length ? about(mastery) : '—'}. That figure leaves out the four checkpoints, the two mastery drills and a capstone; each of their READMEs gives its own estimate.</p></div></section>`;
  const main = `<section class="hero"><p class="kicker">A course by ${escapeHtml(cfg.publisher)}</p><h1>Every Possible <em>Future</em></h1><p class="subtitle">Hands-On Mastery of TLA+</p>` +
    `<p class="lede">${escapeHtml(cfg.blurb)}</p>${stats}${resume}</section>${legend}${parts}${buildCapstoneTeaser()}`;
  page({ path: BASE, title: cfg.title, description: cfg.blurb, bodyClass: 'is-index', main });
}

function buildCapstoneTeaser() {
  const have = cfg.capstones.filter((c) => existsSync(join(ROOT, 'capstones', c, 'README.md')));
  if (!have.length) return '';
  return `<section class="sec"><h2 class="label">Capstones</h2><div class="body"><p><a href="${url('capstone')}">${have.length} capstone options</a>. <code>./tla check --capstone &lt;name&gt;</code> grades job-queue-with-leases, sharded-kv and agent-orchestrator; each README says what a pass does and does not show, and you mark the write-up against its rubric.</p></div></section>`;
}

function buildChapter(c) {
  const core = minutesOf(c.lessons);
  const lessonsHtml = `<ol class="lessons big">${c.lessons.map(lessonRow).join('')}</ol>`;
  // README body, without its hand-written lesson table (the generated list replaces it).
  const body = c.body.replace(/^##\s+Lessons?\b[\s\S]*?(?=^##\s|(?![\s\S]))/im, '');
  const readme = renderDoc(body, c.file, c.bodyLine);
  const ai = ls(join(ROOT, 'chapters', c.dir, 'ai')).filter((d) => isDir(join(ROOT, 'chapters', c.dir, 'ai', d)));
  const extra = [];
  // Anchors match the engine's short-URL map: #NN-review, #NN-aiK, #NN-gate, #NN-gate-twin.
  if (isDir(join(ROOT, 'chapters', c.dir, 'review'))) extra.push(`<li id="${c.n}-review"><span class="lid">${c.n}-review</span> Review a teammate’s spec · <code class="path">chapters/${c.dir}/review/</code> · <code>./tla check ${c.n}-review</code></li>`);
  ai.forEach((d) => { const k = d.split('-')[0]; extra.push(`<li id="${c.n}-ai${k}"><span class="lid">${c.n}-ai${k}</span> AI item · <code class="path">chapters/${c.dir}/ai/${d}/</code> · <code>./tla check ${c.n}-ai${k}</code></li>`); });
  // Gate hints carry data-ex="NN-gate" / "NN-gate-twin", so opening level 3 here is recorded and the
  // progress page can tell a gate "passed with help" (AUTHORING §5.2).
  const gateHints = (id) => {
    const hs = [1, 2, 3].map((k) => {
      const hb = hintBody(c, `${id} hint ${k}`);
      if (!hb) { report.error(`chapters/${c.dir}/HINTS.md`, 0, `missing "### ${id} hint ${k}"`); return ''; }
      return `<details class="hint" data-ex="${id}" data-level="${k}"><summary>Hint ${k}${k === 3 ? ' <span class="muted">(nearly the answer; opening it marks a pass as "passed with help")</span>' : ''}</summary><div class="hint-body">${hb}</div></details>`;
    }).join('');
    return `<div class="hints"><p class="lbl">Hints</p>${hs}</div>`;
  };
  if (isDir(join(ROOT, 'chapters', c.dir, 'gate'))) extra.push(`<li id="${c.n}-gate"><span class="lid">${c.n}-gate</span> Gate · <code>./tla check --gate ${c.n}</code>${gateHints(`${c.n}-gate`)}</li>`);
  if (isDir(join(ROOT, 'chapters', c.dir, 'gate', 'twin'))) extra.push(`<li id="${c.n}-gate-twin"><span class="lid">${c.n}-gate-twin</span> Gate twin, another domain · <code>./tla check --gate ${c.n} --twin</code>${gateHints(`${c.n}-gate-twin`)}</li>`);
  const cpNext = checkpointAfter(c.n);
  if (cpNext) extra.push(`<li><span class="lid">${cpNext.id}</span> <a href="${url('checkpoints', cpNext.id)}">Checkpoint ${cpNext.id}</a> follows this chapter: mixed items from every chapter so far, with no hints.</li>`);
  const main = `<header class="sec hero-c"><p class="label">Chapter</p><div><p class="bignum">${c.n}</p><h1>${escapeHtml(c.title)}</h1>` +
    `<p class="kicker">Part ${c.part} · ${escapeHtml(PART.get(c.part)?.title || '')}</p><ul class="meta"><li>${c.lessons.length} lessons</li><li>${fmtMinutes(core)} of core lessons</li>` +
    `<li>Skills: ${(c.fm.skills || []).map(escapeHtml).join(', ')}</li></ul></div></header>` +
    `<section class="sec"><h2 class="label">Lessons</h2><div class="body">${lessonsHtml}</div></section>` +
    `<section class="sec"><h2 class="label">About</h2><div class="body">${readme}</div></section>` +
    (extra.length ? `<section class="sec"><h2 class="label">Beyond the lessons</h2><div class="body"><ul class="plain">${extra.join('')}</ul></div></section>` : '');
  page({ path: c.href, title: `${c.n} · ${c.title} · ${cfg.short}`, description: `Chapter ${c.n} of ${cfg.title}: ${c.title}.`, bodyClass: 'is-chapter', main });
}

function simplePage(path, label, title, bodyHtml, opts = {}) {
  const main = `<header class="sec hero-c"><p class="label">${escapeHtml(label)}</p><div><h1>${escapeHtml(title)}</h1>${opts.lede ? `<p class="lede">${opts.lede}</p>` : ''}</div></header>${bodyHtml}`;
  page({ path, title: `${title} · ${cfg.short}`, description: opts.description, bodyClass: opts.bodyClass || 'is-page', main });
}

const sec = (label, html, id) => `<section class="sec"${id ? ` id="${id}"` : ''}><h2 class="label">${escapeHtml(label)}</h2><div class="body">${html}</div></section>`;

function buildStart() {
  const p = join(ROOT, 'START.md');
  const src = existsSync(p) ? readFileSync(p, 'utf8') : readFileSync(join(SITE, 'pages', 'start.md'), 'utf8');
  const fm = parseFrontMatter(src);
  const html = renderDoc(fm.body.replace(/^<!--.*-->\s*$/gm, ''), existsSync(p) ? 'START.md' : 'site/pages/start.md', fm.bodyLine);
  if (!existsSync(p)) report.warn('START.md', 0, 'START.md is missing; the start page uses site/pages/start.md');
  simplePage(url('start'), 'Start', 'Set up TLC', sec('Setup', html), { description: 'Codespaces, the dev container, or a manual install, then ./tla doctor.' });
}

function buildReference() {
  const opRows = OPERATORS.map(([a, t, s]) => `<tr><td><code>${escapeHtml(a)}</code></td><td class="glyph">${t}</td><td>${escapeHtml(s)}</td></tr>`).join('');
  const ops = `<div class="table-wrap"><table class="ops"><caption>ASCII, typeset and spoken reading</caption><thead><tr><th scope="col">ASCII</th><th scope="col">Typeset</th><th scope="col">Read aloud as</th></tr></thead><tbody>${opRows}</tbody></table></div>`;
  const refSrc = readFileSync(join(SITE, 'pages', 'reference.md'), 'utf8');
  const refFm = parseFrontMatter(refSrc);
  const chunks = {};
  splitBeats(refFm.body, refFm.bodyLine).beats.forEach((b) => { chunks[b.name] = render(b.text, { file: 'site/pages/reference.md', line0: b.line + 1, link: resolveLink, highlight: highlightTla, error: (m, l) => report.error('site/pages/reference.md', l, m) }); });
  lint.lintProse('site/pages/reference.md', refFm.body, refFm.bodyLine, report);
  // Glossary
  const gSrc = readFileSync(join(SITE, 'pages', 'glossary.md'), 'utf8');
  const gFm = parseFrontMatter(gSrc);
  lint.lintProse('site/pages/glossary.md', gFm.body, gFm.bodyLine, report);
  const terms = gFm.body.split('\n').map((l, k) => ({ l, line: gFm.bodyLine + k })).filter(({ l }) => /^\|/.test(l) && !/^\|\s*-/.test(l)).slice(1).map(({ l, line }) => {
    const [term, def, lesson] = l.replace(/^\||\|$/g, '').split('|').map((x) => x.trim());
    return { term, def, lesson, line };
  }).sort((a, b) => a.term.localeCompare(b.term, 'en', { sensitivity: 'base' }));
  const gl = `<dl class="glossary">${terms.map((t) => {
    const L = lessonById.get(t.lesson);
    const where = L ? `<a href="${L.href}"><span class="lid">${t.lesson}</span> ${escapeHtml(L.title)}</a>` : `<span class="lid">${escapeHtml(t.lesson)}</span>`;
    return `<div id="term-${slugify(t.term)}"><dt>${escapeHtml(t.term)}</dt><dd>${renderInline(t.def, { file: 'site/pages/glossary.md', error: (m) => report.error('site/pages/glossary.md', t.line, m) })} <span class="taught">Taught in ${where}</span></dd></div>`;
  }).join('')}</dl>`;
  const mis = `<ol class="mis">${misconceptions.course.map((m) => {
    const links = m.lessons.map((id) => lessonById.get(id) ? `<a href="${lessonById.get(id).href}">${id}</a>` : `<span class="lid">${id}</span>`).join(', ');
    return `<li id="${m.id.toLowerCase()}"><span class="lid">${m.id}</span> ${escapeHtml(m.text)} <span class="taught">${links}</span></li>`;
  }).join('')}</ol>`;
  const tax = `<p>Every AI fixture in the course carries one of these tags. Lesson 15-01${(() => { const l = lessons.find((x) => x.id === '15-01'); return l ? `, <a href="${l.href}">${escapeHtml(l.title)}</a>,` : ''; })()} gives one example of each and the check that usually reveals it.</p><ul class="tags">${cfg.ai_tags.map((t) => `<li><code>${t}</code></li>`).join('')}</ul>`;
  const toc = `<nav class="toc" aria-label="On this page"><a href="#operators">Operators</a><a href="#decoder">TLC output</a><a href="#glossary">Glossary</a><a href="#misconceptions">Misconceptions</a><a href="#taxonomy">AI taxonomy</a><a href="#evidence">Evidence</a></nav>`;
  simplePage(url('reference'), 'Reference', 'Reference', sec('Contents', toc) + sec('Operators', ops, 'operators') + sec('TLC output', chunks['TLC OUTPUT'] || '', 'decoder') +
    sec('Glossary', gl, 'glossary') + sec('Misconceptions', mis, 'misconceptions') + sec('AI taxonomy', tax, 'taxonomy') + sec('Evidence', chunks.EVIDENCE || '', 'evidence'),
  { description: 'Operator sheet, TLC output decoder, glossary, misconceptions, AI taxonomy and the evidence table.' });
}

function buildLabsPage() {
  const rows = cfg.labs.map((l) => {
    const used = lessons.filter((x) => x.fm.lab === l.id);
    // Plain words for the tiers of AUTHORING §7.11, data first.
    const parts = String(l.tier).split('+').map((t) => t.trim());
    const said = [parts.includes('A') && 'shows data TLC computed at build time', parts.includes('B') && 'computes in your browser from what you build, with its results checked against TLC in CI', parts.includes('local file') && 'reads a TLC trace file you choose, in your browser'].filter(Boolean);
    return `<li id="${l.id}"><h3>${escapeHtml(l.name)}</h3><p class="muted small">${escapeHtml(said.join('; ').replace(/^./, (c) => c.toUpperCase()))}.</p>` +
      `<p>${used.length ? used.map((x) => `<a href="${x.href}"><span class="lid">${x.id}</span> ${escapeHtml(x.title)}</a>`).join(' · ') : '<span class="muted">Not used by a built lesson yet.</span>'}</p></li>`;
  }).join('');
  simplePage(url('labs'), 'Labs', 'Labs', sec('All labs', `<p>Every lab shows data that TLC produced at build time, or checks a fixture against TLC in CI. This is a teaching view. Real checking happens with TLC on your machine.</p><ul class="labs-list">${rows}</ul>`),
    { description: 'The eight in-browser labs and the lessons that use them.' });
}

function buildReview() {
  const all = lessons.flatMap((l) => l.cards.map((c) => ({ ...c, lesson: l })));
  const list = all.length ? all.map((c) => renderCard(c)).join('') : '<p class="muted">No cards yet.</p>';
  simplePage(url('review'), 'Review', 'Spaced review',
    sec('Today', `<div id="review-app" class="review-app" data-cards="${BASE}assets/data/cards.json"><p class="muted">The review queue needs JavaScript. Every card is listed below.</p></div>`) +
    sec('All cards', `<div class="cards-all">${list}</div>`),
    { lede: 'Cards come back after 1, 3, 7 and 21 days. Rate each one honestly; there are no streaks.', description: 'Spaced review of the course cards.' });
}

function buildProgress() {
  const html = `<div id="progress-app" class="progress-app" data-course="${BASE}assets/data/course.json"><p class="muted">Progress lives in this browser and needs JavaScript to show. Nothing is sent anywhere.</p></div>`;
  simplePage(url('progress'), 'Progress', 'Your progress', sec('Overview', html) +
    sec('Your data', `<p>Everything on this page is stored in this browser only, under one key. You can export it, import it on another machine, or erase it. Erasing removes this course’s data and nothing else.</p>` +
      `<div class="data-tools" hidden><p><button type="button" class="btn" data-action="export">Export progress</button> <button type="button" class="btn danger" data-action="erase">Erase progress</button></p>` +
      `<label class="paste-l" for="import-text">Paste a line from <code>./tla progress</code> or an exported file</label><textarea id="import-text" rows="3" spellcheck="false"></textarea>` +
      `<p><button type="button" class="btn" data-action="import">Import</button> <label class="filebtn btn">Import a file<input type="file" accept=".json,application/json" data-action="import-file"></label></p>` +
      `<p class="data-msg" role="status" aria-live="polite"></p></div>`, 'data'),
  { lede: 'Shown, never gated. Mastery here is measured by tools, and every tool runs on your machine.', description: 'Lessons, predictions, calibration, gates and spaced review, stored only in your browser.', bodyClass: 'is-page is-progress' });
}

function buildRepoDocPages() {
  for (const cp of cfg.checkpoints) {
    const f = `checkpoints/${cp.dir}/README.md`;
    if (!existsSync(join(ROOT, f))) continue;
    const fm = parseFrontMatter(readFileSync(join(ROOT, f), 'utf8'));
    const before = [...lessons].reverse().find((l) => l.ch.n === cp.after);
    const after = lessons.find((l) => l.ch.n > cp.after);
    const pn = `<section class="sec end" aria-label="Next steps"><p class="label">Then</p><div class="body"><nav class="pn" aria-label="Previous and next">` +
      `${before ? `<a class="prev" href="${before.href}"><span class="lbl">Previous</span><span class="lid">${before.id}</span> ${escapeHtml(before.title)}</a>` : '<span></span>'}` +
      `${after ? `<a class="next" href="${after.href}"><span class="lbl">Next</span><span class="lid">${after.id}</span> ${escapeHtml(after.title)}</a>` : '<span></span>'}` +
      `</nav></div></section>`;
    simplePage(url('checkpoints', cp.id), 'Checkpoint', `${cp.id}: after chapter ${cp.after}`, sec('About', renderDoc(fm.body, f, fm.bodyLine)) + pn);
  }
  const caps = cfg.capstones.filter((c) => existsSync(join(ROOT, 'capstones', c, 'README.md')));
  if (caps.length) {
    simplePage(url('capstone'), 'Capstone', 'Capstones', caps.map((c) => {
      const f = `capstones/${c}/README.md`;
      const fm = parseFrontMatter(readFileSync(join(ROOT, f), 'utf8'));
      return sec(c.replace(/-/g, ' '), renderDoc(fm.body, f, fm.bodyLine, { idPrefix: `${c}-` }), c);
    }).join(''));
  }
}

function build404() {
  simplePage(`${BASE}404.html`, '404', 'No such page', sec('Try', `<p>That page is not part of the course. The <a href="${BASE}">course map</a> lists every chapter and lesson.</p>`), { bodyClass: 'is-page is-404' });
}

/* ------------------------------------------------------------------ */
/* Write                                                               */
/* ------------------------------------------------------------------ */

lessons.forEach(buildLesson);
chapters.forEach(buildChapter);
buildIndex();
buildStart();
buildReference();
buildLabsPage();
buildReview();
buildProgress();
buildRepoDocPages();
build404();

rmSync(OUT, { recursive: true, force: true });
mkdirSync(DIST, { recursive: true });
const write = (p, s) => { mkdirSync(dirname(p), { recursive: true }); writeFileSync(p, s); };
for (const pg of pages) {
  const target = pg.path.endsWith('.html') ? join(OUT, pg.path) : join(OUT, pg.path, 'index.html');
  write(target, pg.html);
}

// Assets: course.css, theme.js, course.js, labs/*.js, favicon; the shared value parser.
const copyTree = (from, to) => { for (const e of ls(from)) { const p = join(from, e); if (isDir(p)) copyTree(p, join(to, e)); else { mkdirSync(to, { recursive: true }); copyFileSync(p, join(to, e)); } } };
copyTree(join(SITE, 'assets'), join(DIST, 'assets'));
copyFileSync(join(SITE, 'lib', 'tla-value.mjs'), join(DIST, 'assets', 'labs', 'tla-value.js'));
// Trace Theater's parser: one file for Node (tests, fuzzer) and the browser worker.
writeFileSync(join(DIST, 'assets', 'labs', 'trace-parse.js'), readFileSync(join(SITE, 'lib', 'trace-parse.mjs'), 'utf8').replace("from './tla-value.mjs'", "from './tla-value.js'"));
// Ship the stylesheet minified: comments and whitespace only, nothing semantic.
// (Spaces before ":" are kept, so descendant pseudo-class selectors survive.)
const cssSrc = readFileSync(join(SITE, 'assets', 'course.css'), 'utf8');
writeFileSync(join(DIST, 'assets', 'course.css'), '/* SPDX-License-Identifier: MIT */\n' + cssSrc.replace(/\/\*[\s\S]*?\*\//g, '')
  .replace(/\s+/g, ' ').replace(/\s*([{};,>])\s*/g, '$1').replace(/:\s+/g, ':').replace(/;}/g, '}').trim() + '\n');
for (const [target, src] of labCopies) { mkdirSync(dirname(join(DIST, target)), { recursive: true }); copyFileSync(src, join(DIST, target)); }

// Data for the review queue, the progress page and "resume".
const cardJson = lessons.flatMap((l) => l.cards.map((c) => ({
  id: c.id, lesson: l.id, href: l.href, title: l.title,
  q: renderInline(c.q || '', { file: l.file, link: resolveLink }), a: renderInline(c.a || '', { file: l.file, link: resolveLink }),
})));
write(join(DIST, 'assets', 'data', 'cards.json'), JSON.stringify(cardJson));
write(join(DIST, 'assets', 'data', 'course.json'), JSON.stringify({
  title: cfg.title,
  lessons: lessons.map((l) => ({ id: l.id, title: l.title, href: l.href, chapter: l.ch.n, track: l.fm.track, minutes: l.fm.minutes })),
  chapters: chapters.map((c) => ({ n: c.n, title: c.title, href: c.href, gate: c.fm.gate === 'true' })),
  exercises: chapters.flatMap((c) => c.exercises.map((e) => ({ id: e.id, tier: e.fm.tier, lesson: String(e.fm.lesson) }))),
}));

// _headers, _redirects, sitemap.xml
write(join(OUT, '_headers'), `${BASE}*
  Strict-Transport-Security: max-age=31536000
  Content-Security-Policy: default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self'; font-src 'self'; connect-src 'self'; worker-src 'self'; object-src 'none'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'
  X-Content-Type-Options: nosniff
  X-Frame-Options: DENY
  Referrer-Policy: strict-origin-when-cross-origin
  Permissions-Policy: camera=(), microphone=(), geolocation=(), browsing-topics=()
`);
// Short URLs (§9.1): lessons at /NN-LL, everything else at /x/<ID>. The engine's
// generated/short-urls.json is the source of truth; the build adds what it can
// derive itself (so a fresh checkout still gets working short URLs) and reports
// any disagreement.
const shortMap = new Map();
for (const c of chapters) {
  shortMap.set(c.n, c.href);
  if (isDir(join(ROOT, 'chapters', c.dir, 'review'))) shortMap.set(`${c.n}-review`, `${c.href}#${c.n}-review`);
  if (isDir(join(ROOT, 'chapters', c.dir, 'gate'))) shortMap.set(`${c.n}-gate`, `${c.href}#${c.n}-gate`);
  if (isDir(join(ROOT, 'chapters', c.dir, 'gate', 'twin'))) shortMap.set(`${c.n}-gate-twin`, `${c.href}#${c.n}-gate-twin`);
  ls(join(ROOT, 'chapters', c.dir, 'ai')).forEach((d) => { const k = d.split('-')[0]; if (/^\d+$/.test(k)) shortMap.set(`${c.n}-ai${k}`, `${c.href}#${c.n}-ai${k}`); });
  for (const e of c.exercises) { const l = lessonById.get(String(e.fm.lesson)); if (l) shortMap.set(e.id, `${l.href}#${e.id}`); }
}
for (const l of lessons) shortMap.set(l.id, l.href);
const engineMap = join(ROOT, 'generated', 'short-urls.json');
if (existsSync(engineMap)) {
  const urls = readJson(engineMap).urls || {};
  for (const [id, to] of Object.entries(urls)) {
    if (shortMap.has(id) && shortMap.get(id) !== to) report.error('generated/short-urls.json', 0, `short URL for ${id} is ${to}, but the site builds ${shortMap.get(id)} (run ./tla gen)`);
    shortMap.set(id, to);
  }
}
const redirects = [];
const red = (from, to) => { redirects.push([from, to]); redirects.push([from + '/', to]); };
for (const [id, to] of [...shortMap].sort()) {
  if (/^\d\d-\d\d$/.test(id) || /^\d\d$/.test(id)) red(`${BASE}${id}`, to);
  red(`${BASE}x/${id}`, to);
}
write(join(OUT, '_redirects'), redirects.map(([a, b]) => `${a} ${b} 301`).join('\n') + '\n');
// Every redirect must land on a built page and, if it has one, an existing anchor.
for (const [id, to] of shortMap) {
  const [p, frag] = to.split('#');
  const pg = pages.find((x) => x.path === p);
  if (!pg) { report.error('_redirects', 0, `short URL ${id} points to ${p}, which the build did not produce`); continue; }
  if (frag && !pg.html.includes(` id="${frag}"`)) report.error('_redirects', 0, `short URL ${id} points to #${frag}, which is not on ${p}`);
}
const sitemap = pages.filter((p) => !p.path.endsWith('404.html')).map((p) => `  <url><loc>${ORIGIN}${p.path}</loc></url>`).join('\n');
write(join(DIST, 'sitemap.xml'), `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n${sitemap}\n</urlset>\n`);

/* ------------------------------------------------------------------ */
/* Built-output lints                                                  */
/* ------------------------------------------------------------------ */

for (const pg of pages) lint.lintHtml(`dist${pg.path}`, pg.html, report);
const jsWalk = (d) => ls(d).flatMap((e) => (isDir(join(d, e)) ? jsWalk(join(d, e)) : e.endsWith('.js') ? [join(d, e)] : []));
for (const f of jsWalk(join(DIST, 'assets'))) lint.lintJs(relative(OUT, f), readFileSync(f, 'utf8'), report);
const css = readFileSync(join(DIST, 'assets', 'course.css'), 'utf8');
if (/url\(\s*['"]?(https?:|data:)/i.test(css) || /@import/i.test(css)) report.error('assets/course.css', 0, 'CSS may not load external or data: resources');
const labCss = join(DIST, 'assets', 'labs', 'labs.css');
if (existsSync(labCss)) {
  const t = readFileSync(labCss, 'utf8').replace(/\/\*[\s\S]*?\*\//g, '');
  if (/url\(|@import/i.test(t)) report.error('assets/labs/labs.css', 0, 'lab CSS may not load resources');
  if (/#[0-9a-f]{3,8}\b|\b(rgba?|hsla?)\(/i.test(t)) report.error('assets/labs/labs.css', 0, 'lab CSS must take colours from the course tokens (var(--…)), not set its own');
}
const tokens = lint.checkTokens(css, cfg, report);
const budgets = lint.checkBudgets(join(DIST, 'assets'), report);
lint.checkLinks(OUT, BASE, new Set(redirects.map(([a]) => a.replace(/\/$/, ''))), report);
// No absolute local paths in anything we wrote.
for (const pg of pages) if (/\/home\/[a-z]|\/Users\/[A-Za-z]|\/tmp\/|[A-Z]:\\Users\\/.test(pg.html)) report.error(`dist${pg.path}`, 0, 'absolute local path in output');

if (!QUIET) {
  report.print();
  const minC = Math.min(...tokens.pairs.map((p) => p.ratio));
  console.log(`\nbuilt ${pages.length} pages from ${relative(process.cwd(), ROOT) || '.'} into ${relative(process.cwd(), OUT) || '.'}: ${chapters.length} chapters, ${lessons.length} lessons`);
  console.log(`budgets: course.css ${(budgets.css / 1024).toFixed(1)} KB / 20 KB, lab runtime ${(budgets.runtimeGz / 1024).toFixed(1)} KB gz / 30 KB, ${budgets.models.filter((m) => !/(cards|course)\.json$/.test(m.file)).length} lab models`);
  if (budgets.labModules?.length) console.log(`lab modules (gz): ${budgets.labModules.map((m) => `${m.file} ${(m.gz / 1024).toFixed(1)} KB`).join(', ')}`);
  console.log(`tokens: lowest text contrast ${minC.toFixed(2)}:1; accent hue distance ≥ ${Math.min(...tokens.hue.map((h) => h.dist)).toFixed(1)}°`);
  console.log(`lint: ${report.errors.length} errors, ${report.warnings.length} warnings`);
}
process.exit(report.errors.length ? 1 : 0);
