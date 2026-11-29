// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Lints run by site/build.mjs. Errors fail the build; warnings are printed.
//   - front matter (lessons, chapter READMEs, exercise READMEs)       §7.3
//   - lesson anatomy, commit/card blocks, directives, tla fragments   §3.1, §7.4
//   - prose: banned words §2, framing §11.6, hand-typed numbers §11.2
//   - built HTML/JS: CSP compliance, asset paths, links              §9.7
//   - byte budgets, token contrast, accent hue distance              §9.5, §9.7, §10

import { readFileSync, readdirSync, statSync, existsSync } from 'node:fs';
import { join, relative } from 'node:path';
import { gzipSync } from 'node:zlib';
import { BEATS, BANDS, stripInline } from './md.mjs';

export class Report {
  constructor() { this.errors = []; this.warnings = []; }
  error(file, line, msg) { this.errors.push({ file, line, msg }); }
  warn(file, line, msg) { this.warnings.push({ file, line, msg }); }
  print(log = console.log) {
    const f = (x) => `${x.file}${x.line ? `:${x.line}` : ''}  ${x.msg}`;
    for (const w of this.warnings) log(`warning  ${f(w)}`);
    for (const e of this.errors) log(`error    ${f(e)}`);
  }
}

/* ------------------------------------------------------------------ */
/* Front matter                                                        */
/* ------------------------------------------------------------------ */

const LESSON_KEYS = { id: 1, title: 1, minutes: 1, track: 1, lab: 1, skills: 1, recall: 1, lab_model: 0, milestone: 0 };
const CHAPTER_KEYS = { chapter: 1, title: 1, part: 1, skills: 1, gate: 1 };
const EXERCISE_KEYS = { id: 1, tier: 1, minutes: 1, lesson: 1 };

function keysCheck(data, spec, file, report) {
  for (const k of Object.keys(data)) if (!(k in spec)) report.error(file, 1, `unknown front-matter key "${k}"`);
  for (const [k, req] of Object.entries(spec)) if (req && !(k in data)) report.error(file, 1, `missing front-matter key "${k}"`);
}

export function expectedTrack(id, cfg) {
  const ch = id.slice(0, 2);
  return cfg.essentials.chapters.includes(ch) || cfg.essentials.lessons.includes(id) ? 'essentials' : 'core';
}

export function lintLessonFrontMatter(fm, file, expectId, cfg, report) {
  keysCheck(fm, LESSON_KEYS, file, report);
  if (fm.id !== expectId) report.error(file, 1, `id "${fm.id}" does not match the file path (expected ${expectId})`);
  if (!Number.isInteger(fm.minutes) || fm.minutes < 1 || fm.minutes > 45) report.error(file, 1, `minutes must be an integer from 1 to 45 (core minutes, §3.1)`);
  if (!['essentials', 'core'].includes(fm.track)) report.error(file, 1, 'track must be essentials or core');
  else if (fm.track !== expectedTrack(expectId, cfg)) report.error(file, 1, `track should be ${expectedTrack(expectId, cfg)} for ${expectId} (§4.0)`);
  const labs = cfg.labs.map((l) => l.id);
  if (fm.lab !== 'none' && !labs.includes(fm.lab)) report.error(file, 1, `unknown lab "${fm.lab}"`);
  if (fm.lab && fm.lab !== 'none' && !fm.lab_model) report.error(file, 1, 'lab_model is required when lab is not none');
  if (!Array.isArray(fm.skills) || !fm.skills.length) report.error(file, 1, 'skills must be a non-empty list');
  else for (const s of fm.skills) if (!cfg.skills.includes(s)) report.error(file, 1, `unknown skill tag "${s}"`);
  if (!Array.isArray(fm.recall)) report.error(file, 1, 'recall must be a list of card ids');
  else for (const r of fm.recall) if (!/^\d\d-\d\d-[a-z]$/.test(String(r))) report.error(file, 1, `recall id "${r}" is not a card id (NN-LL-x)`);
  const msLesson = Object.entries(cfg.milestones).find(([, l]) => l === expectId);
  if ('milestone' in fm) {
    if (cfg.milestones[String(fm.milestone)] !== expectId) report.error(file, 1, `milestone ${fm.milestone} does not belong to ${expectId} (§5.4)`);
  } else if (msLesson) report.error(file, 1, `${expectId} is milestone ${msLesson[0]} and needs "milestone: ${msLesson[0]}"`);
}

export function lintChapterFrontMatter(fm, file, chapter, report) {
  keysCheck(fm, CHAPTER_KEYS, file, report);
  if (Number(fm.chapter) !== Number(chapter.n)) report.error(file, 1, `chapter ${fm.chapter} does not match the folder ${chapter.dir}`);
  if (fm.title !== chapter.title) report.error(file, 1, `title "${fm.title}" differs from the curriculum title "${chapter.title}" (§4.2)`);
  if (fm.part !== chapter.part) report.error(file, 1, `part ${fm.part} differs from the curriculum part ${chapter.part}`);
  if (!['true', 'false'].includes(String(fm.gate))) report.error(file, 1, 'gate must be true or false');
}

export function lintExerciseFrontMatter(fm, file, expectId, cfg, report) {
  keysCheck(fm, EXERCISE_KEYS, file, report);
  if (fm.id !== expectId) report.error(file, 1, `id "${fm.id}" does not match the folder (expected ${expectId})`);
  if (!cfg.tiers.includes(fm.tier)) report.error(file, 1, `unknown tier "${fm.tier}"`);
  if (!Number.isInteger(fm.minutes) || fm.minutes < 1) report.error(file, 1, 'minutes must be a positive integer');
  if (!/^\d\d-\d\d$/.test(String(fm.lesson))) report.error(file, 1, 'lesson must be a lesson ID (NN-LL)');
}

/* ------------------------------------------------------------------ */
/* Prose                                                               */
/* ------------------------------------------------------------------ */

/**
 * Extract prose from markdown source for the prose lints. Returns blocks of
 * { line, text } with code, data blocks, {{…}}, comments and URLs removed, plus
 * the lint-allow markers found.
 */
export function extractProse(src, line0 = 1) {
  const lines = String(src).replace(/\r\n?/g, '\n').split('\n');
  const blocks = [];
  const allows = [];
  let cur = null;
  let fence = null;
  let inComment = false;
  const flush = () => { if (cur) blocks.push(cur); cur = null; };
  lines.forEach((raw, k) => {
    const line = line0 + k;
    if (fence) { if (new RegExp(`^\\${fence[0]}{${fence.length},}\\s*$`).test(raw)) fence = null; return; }
    const f = /^(`{3,}|~{3,})/.exec(raw);
    if (f) { flush(); fence = f[1]; return; }
    let text = raw;
    if (inComment) { if (text.includes('-->')) { inComment = false; text = text.slice(text.indexOf('-->') + 3); } else return; }
    text = text.replace(/<!--([\s\S]*?)-->/g, (all, body) => { if (/^\s*lint-allow:/.test(body)) allows.push({ line, text: body.trim() }); return ' '; });
    if (text.includes('<!--')) { const b = text.slice(text.indexOf('<!--') + 4); if (/^\s*lint-allow:/.test(b)) allows.push({ line, text: b.trim() }); text = text.slice(0, text.indexOf('<!--')); inComment = true; }
    const d = /^:::([a-z-]+)\s*(.*)$/.exec(text);
    if (d) {
      flush();
      if (d[1] === 'fold') blocks.push({ line, text: d[2], kind: 'fold' });
      const cap = /caption="([^"]*)"/.exec(d[2]);
      if (cap) blocks.push({ line, text: cap[1], kind: 'caption' });
      return;
    }
    if (!text.trim()) { flush(); return; }
    text = text.replace(/`+[^`]*`+/g, ' ').replace(/\{\{[^}]*\}\}/g, ' ').replace(/\]\([^)]*\)/g, '] ').replace(/https?:\/\/\S+/g, ' ');
    if (!cur) cur = { line, text: '' };
    cur.text += (cur.text ? '\n' : '') + text;
  });
  flush();
  return { blocks, allows };
}

function allowFor(allows, kind, line, report, file) {
  // A marker covers its own line and the paragraph that follows it (up to 8 lines).
  return allows.some((a) => {
    const m = /^lint-allow:\s*([a-z-]+)\s*(.*)$/.exec(a.text);
    if (!m) return false;
    if (!/reason=\S/.test(m[2])) { report.error(file, a.line, 'lint-allow markers need reason=…'); return false; }
    return m[1] === kind && line >= a.line && line <= a.line + 8;
  });
}

const NUM_NEAR = /^(states?|steps?|depth|distinct|generated|traces?|counterexamples?|behaviou?rs?)$/i;
const NEG = /\b(not|never|no|cannot|can't|doesn't|don't|isn't|won't|without|nothing)\b|n't\b/i;

export function lintProse(file, src, line0, report, extra = []) {
  const { blocks, allows } = extractProse(src, line0);
  const allAllows = [...allows, ...extra];
  for (const b of blocks) {
    const lineAt = (idx) => b.line + (b.text.slice(0, idx).match(/\n/g) || []).length;
    const t = b.text;
    const rules = [
      [/\b(simply|obviously|trivially|crazy)\b/gi, (m) => `banned word "${m}" (§2)`, 'banned'],
      [/\bsanity[- ]checks?\b/gi, () => 'write "vacuity check", not "sanity check" (§2)', 'banned'],
      [/\b(slave|whitelist|blacklist)\b|\bmaster[\s/-]+slave\b/gi, (m) => `banned word "${m}" (§2)`, 'banned'],
      [/\bjust\b(?!\s+(enough|as)\b)/gi, () => '"just" as a minimiser is banned (§2); use lint-allow: just if it is not one', 'just'],
    ];
    for (const [rx, msg, kind] of rules) {
      for (const m of t.matchAll(rx)) {
        const ln = lineAt(m.index);
        if (!allowFor(allAllows, kind, ln, report, file)) report.error(file, ln, msg(m[0]));
      }
    }
    for (const m of t.matchAll(/\b(proves|proved|proof that|guarantees?|guaranteed|verified correct|bug-free|AI-proof|exactly[- ]once|the future of)\b/gi)) {
      const ln = lineAt(m.index);
      const before = t.slice(Math.max(0, m.index - 60), m.index);
      const quoted = (before.split('"').length - 1) % 2 === 1 || /[“‘][^”’]*$/.test(before);
      const negated = NEG.test(before.split(/\s+/).slice(-5).join(' '));
      if (quoted || negated) continue;
      if (!allowFor(allAllows, 'proves', ln, report, file)) report.error(file, ln, `framing word "${m[0]}" (§11.6); reword or add lint-allow: proves with a reason`);
    }
    // Hand-typed numbers (§11.2), sentence by sentence.
    for (const sent of t.split(/(?<=[.!?])\s+/)) {
      const words = sent.split(/\s+/).filter(Boolean);
      const constants = new Set([...sent.matchAll(/\b[A-Z][A-Za-z0-9_]*\s*=\s*(\d+)/g)].map((x) => x[1]));
      words.forEach((w, k) => {
        if (!/\d/.test(w)) return;
        const bare = w.replace(/[^\w%.-]/g, '');
        if (/^\d\d-\d\d(-[\w-]+)?$/.test(bare) || /^(CP|M|D|L|g)\d+$/i.test(bare) || /^\d\d-(mx|gate|review|ai\d)/.test(bare)) return;
        if (/^(chapters?|lessons?|part|milestone|level|hint|CP)$/i.test((words[k - 1] || '').replace(/\W/g, ''))) return;
        const digits = bare.match(/\d+/g) || [];
        if (digits.every((d) => constants.has(d))) return;
        const near = words.slice(Math.max(0, k - 5), k + 6).some((x) => NUM_NEAR.test(x.replace(/[^\w]/g, '')));
        if (!near) return;
        const idx = t.indexOf(sent) + sent.indexOf(w);
        const ln = lineAt(Math.max(0, idx));
        if (!allowFor(allAllows, 'number', ln, report, file)) report.error(file, ln, `hand-typed number "${w}" near a count word (§11.2); use {{fact …}} or lint-allow: number`);
      });
    }
  }
  return blocks;
}

export function wordCount(s) {
  return stripInline(String(s)).split(/\s+/).filter((w) => /[\p{L}\p{N}]/u.test(w)).length;
}

/* ------------------------------------------------------------------ */
/* Lessons                                                             */
/* ------------------------------------------------------------------ */

/**
 * @param o { file, id, fm, pre, beats, perBeat: {name: collect}, cfg, misc: Set, tlaFiles: () => [{path, text}], exists(path), readRepo(path), isModelChecking }
 */
export function lintLesson(o, report) {
  const { file, id, fm, cfg } = o;
  const ch = id.slice(0, 2);
  // Before the first beat: only the SPDX comment.
  const pre = o.pre.text.replace(/<!--\s*SPDX-License-Identifier:[^>]*-->/, '').trim();
  if (!/<!--\s*SPDX-License-Identifier:\s*CC-BY-NC-SA-4\.0\s*-->/.test(o.pre.text)) report.error(file, o.pre.line, 'the SPDX comment must follow the front matter');
  if (pre) report.error(file, o.pre.line, 'only the SPDX comment may come before ## RECALL');
  // Beats, in order.
  const names = o.beats.map((b) => b.name);
  let last = -1;
  for (const b of o.beats) {
    const k = BEATS.indexOf(b.name);
    if (k < 0) { report.error(file, b.line, `"## ${b.name}" is not a lesson beat (${BEATS.join(', ')})`); continue; }
    if (k <= last) report.error(file, b.line, `"## ${b.name}" is out of order or repeated`);
    last = Math.max(last, k);
  }
  for (const req of BEATS.filter((x) => x !== 'YOUR SYSTEM')) if (!names.includes(req)) report.error(file, 1, `missing "## ${req}"`);
  if ('milestone' in fm && !names.includes('YOUR SYSTEM')) report.error(file, 1, 'milestone lessons need "## YOUR SYSTEM"');
  if (!('milestone' in fm) && names.includes('YOUR SYSTEM')) report.error(file, 1, '"## YOUR SYSTEM" belongs only in milestone lessons');

  const all = { commits: [], cards: [], directives: [], fences: [] };
  for (const [beat, c] of Object.entries(o.perBeat)) {
    for (const k of Object.keys(all)) for (const x of c[k] || []) all[k].push({ ...x, beat });
  }
  // Commits
  const commits = all.commits;
  const inCommit = commits.filter((c) => c.beat === 'COMMIT');
  if (inCommit.length < 1 || inCommit.length > 2) report.error(file, 1, `COMMIT needs one or two commit blocks (found ${inCommit.length})`);
  for (const c of commits) if (c.beat !== 'COMMIT') report.error(file, c.line, 'commit blocks belong in ## COMMIT');
  const ids = new Set();
  const reveals = new Set(all.directives.filter((d) => d.name === 'reveal').map((d) => d.args.pos[0]));
  for (const c of commits) {
    if (!c.id) report.error(file, c.line, 'commit block needs an id');
    else if (ids.has(c.id)) report.error(file, c.line, `commit id "${c.id}" is repeated`);
    ids.add(c.id);
    if (!c.prompt) report.error(file, c.line, 'commit block needs a prompt');
    else if (wordCount(c.prompt) > 60) report.warn(file, c.line, `COMMIT prompt has ${wordCount(c.prompt)} words (target at most 60)`);
    if (c.id && !reveals.has(c.id)) report.error(file, c.line, `commit "${c.id}" has no :::reveal ${c.id}`);
    if (c.kind === 'choice') {
      if (c.choices.length < 2) report.error(file, c.line, 'a choice commit needs at least two choices');
      const right = c.choices.filter((x) => x.correct);
      if (right.length !== 1) report.error(file, c.line, `a choice commit needs exactly one correct choice (found ${right.length})`);
      const keys = new Set();
      for (const x of c.choices) {
        if (keys.has(x.key)) report.error(file, x.line, `choice key "${x.key}" is repeated`);
        keys.add(x.key);
        if (x.correct) continue;
        if (!x.misc) report.error(file, x.line, `wrong choice "${x.key}" must name a misconception tag (misc=…)`);
        else if (!o.misc.has(x.misc)) report.error(file, x.line, `unknown misconception tag "${x.misc}" (site/misconceptions.json or the AI taxonomy)`);
        if (!c.feedback[x.key]) report.error(file, x.line, `wrong choice "${x.key}" needs a feedback line`);
      }
      for (const k of Object.keys(c.feedback)) if (!keys.has(k)) report.error(file, c.line, `feedback for unknown choice "${k}"`);
      if (c.answer !== null || Object.keys(c.bands).length) report.error(file, c.line, 'a choice commit takes choices and feedback, not answer or band');
    } else if (c.kind === 'number') {
      if (c.answer === null || !/^-?\d+$/.test(String(c.answer).trim())) report.error(file, c.line, `number commit answer must resolve to an integer (got "${c.answer}")`);
      if (!c.bands.exact) report.error(file, c.line, 'number commit needs an exact band');
      for (const b of BANDS) {
        const band = c.bands[b];
        if (!band) { if (b !== 'exact') report.error(file, c.line, `number commit needs a "${b}" band with feedback`); continue; }
        if (b !== 'exact' && !band.text) report.error(file, band.line, `band "${b}" needs written feedback`);
        if (['low', 'high', 'other'].includes(b)) {
          if (!band.misc) report.error(file, band.line, `band "${b}" must name a misconception tag (misc=…)`);
          else if (!o.misc.has(band.misc)) report.error(file, band.line, `unknown misconception tag "${band.misc}"`);
        } else if (band.misc && !o.misc.has(band.misc)) report.error(file, band.line, `unknown misconception tag "${band.misc}"`);
      }
      if (c.choices.length) report.error(file, c.line, 'a number commit takes answer and band lines, not choices');
    } else report.error(file, c.line, `commit kind must be choice or number (got "${c.kind}")`);
  }
  for (const r of reveals) if (r && !ids.has(r)) report.error(file, 1, `:::reveal ${r} has no matching commit`);
  // Cards
  const cards = all.cards;
  if (cards.length !== 2) report.error(file, 1, `a lesson needs exactly two cards (found ${cards.length})`);
  const cardIds = new Set();
  for (const c of cards) {
    if (c.beat !== 'CARDS') report.error(file, c.line, 'card blocks belong in ## CARDS');
    if (!c.id || !new RegExp(`^${id}-[a-z]$`).test(c.id)) report.error(file, c.line, `card id "${c.id}" must be ${id}-a, ${id}-b, …`);
    if (cardIds.has(c.id)) report.error(file, c.line, `card id "${c.id}" is repeated`);
    cardIds.add(c.id);
    if (!c.q || !c.a) report.error(file, c.line, 'a card needs q and a');
  }
  // Directives
  const dirs = all.directives;
  const has = (n) => dirs.some((d) => d.name === n);
  if (o.isModelChecking && !has('did-not-show')) report.error(file, 1, 'model-checking lessons need a :::did-not-show box (§3.1)');
  if (cfg.lying_chapters.includes(ch) && !has('lying')) report.error(file, 1, `lessons in chapters ${cfg.lying_chapters.join(', ')} need a :::lying card`);
  if (cfg.doesnt_buy_chapters.includes(ch) && !has('doesnt-buy')) report.error(file, 1, `lessons in chapters ${cfg.doesnt_buy_chapters.join(', ')} need a :::doesnt-buy box`);
  const labs = dirs.filter((d) => d.name === 'lab');
  if (fm.lab && fm.lab !== 'none' && !labs.length) report.error(file, 1, `front matter names lab "${fm.lab}" but the lesson has no :::lab`);
  for (const d of labs) {
    if (d.args.pos[0] !== fm.lab) report.error(file, d.line, `:::lab ${d.args.pos[0]} differs from front-matter lab "${fm.lab}"`);
    if (d.args.kv.model !== fm.lab_model) report.error(file, d.line, `:::lab model=${d.args.kv.model} differs from lab_model "${fm.lab_model}"`);
    const cap = d.args.kv.caption || '';
    if (!/^What you['’]re looking at:/.test(cap)) report.error(file, d.line, 'lab caption must start with "What you\'re looking at:"');
    if (wordCount(cap) > 40) report.warn(file, d.line, `lab caption has ${wordCount(cap)} words (target at most 40)`);
  }
  for (const d of dirs.filter((x) => x.name === 'fold')) {
    if (!/^Write something before opening/.test(d.raw.trim())) report.warn(file, d.line, 'Socratic folds should be marked "Write something before opening"');
  }
  for (const d of dirs.filter((x) => x.name === 'did-not-show')) {
    const w = wordCount(d.body.replace(/```[\s\S]*?```/g, ''));
    if (w < 40 || w > 120) report.warn(file, d.line, `:::did-not-show has ${w} words (target 40-120)`);
  }
  // tla fragments
  for (const f of all.fences.filter((x) => x.lang === 'tla')) {
    const norm = (s) => s.replace(/\r\n?/g, '\n').split('\n').map((l) => l.trimEnd()).join('\n').trim();
    const frag = norm(f.code);
    if (f.src) {
      if (!o.exists(f.src)) report.error(file, f.line, `tla fence src= file not found: ${f.src}`);
      else if (!norm(o.readRepo(f.src)).includes(frag)) report.error(file, f.line, `tla fragment does not appear verbatim in ${f.src}`);
    } else if (!o.tlaFiles().some((t) => norm(t.text).includes(frag))) {
      report.error(file, f.line, 'tla fragment is not part of any .tla file in the repository; add src=<path>');
    }
  }
  // Lengths
  const proseWords = (s) => wordCount(extractProse(s).blocks.map((b) => b.text).join(' '));
  const total = o.beats.filter((b) => b.name !== 'CARDS').reduce((n, b) => n + proseWords(b.text), 0);
  if (total < 1200 || total > 2200) report.warn(file, 1, `lesson prose is ${total} words (target 1,200-2,200)`);
  const reason = o.beats.find((b) => b.name === 'REASON');
  if (reason) { const w = proseWords(reason.text); if (w < 500 || w > 1000) report.warn(file, reason.line, `REASON is ${w} words (target 500-1,000)`); }
}

/* ------------------------------------------------------------------ */
/* Built output                                                        */
/* ------------------------------------------------------------------ */

export function lintHtml(file, html, report) {
  for (const m of html.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script>/gi)) {
    if (!/\bsrc\s*=/.test(m[1]) || m[2].trim()) report.error(file, 0, 'inline <script> (CSP: script-src \'self\')');
  }
  if (/<style\b/i.test(html)) report.error(file, 0, 'inline <style> (CSP: style-src \'self\')');
  for (const m of html.matchAll(/<[a-z][^>]*>/gi)) {
    const tag = m[0];
    if (/\son[a-z]+\s*=/i.test(tag)) report.error(file, 0, `inline event handler: ${tag.slice(0, 80)}`);
    if (/\sstyle\s*=/i.test(tag)) report.error(file, 0, `inline style attribute: ${tag.slice(0, 80)}`);
  }
  for (const m of html.matchAll(/\s(src|href|action|poster|data)\s*=\s*"([^"]*)"/gi)) {
    const [, attr, url] = m;
    if (/^javascript:/i.test(url)) report.error(file, 0, `javascript: URL in ${attr}`);
    if (attr.toLowerCase() !== 'href' && /^(https?:)?\/\//i.test(url)) report.error(file, 0, `external URL in ${attr}: ${url}`);
    if (/^\/(?!\/)/.test(url) && !url.startsWith('/learn/tla-plus/')) report.error(file, 0, `root-absolute ${attr} outside /learn/tla-plus/: ${url}`);
    if (/^data:/i.test(url)) report.error(file, 0, `data: URL in ${attr} (CSP)`);
  }
}

export function lintJs(file, src, report) {
  const code = src.replace(/\/\/[^\n]*|\/\*[\s\S]*?\*\//g, '');
  const rules = [
    [/\beval\s*\(/, 'eval('],
    [/\bnew\s+Function\b|\bFunction\s*\(/, 'Function constructor'],
    [/setAttribute\(\s*['"]style['"]/, "setAttribute('style', …)"],
    [/localStorage\.clear\s*\(/, 'localStorage.clear() (the origin is shared with other courses)'],
    [/document\.write\s*\(/, 'document.write'],
    [/\.innerHTML\s*=|insertAdjacentHTML/, 'innerHTML (use textContent and DOM nodes)'],
    [/\bfetch\(\s*['"`]https?:/, 'fetch of an external URL'],
    [/\.cssText\s*=|\.style\s*=\s*['"`]/, 'string style assignment'],
  ];
  for (const [rx, what] of rules) if (rx.test(code)) report.error(file, 0, `forbidden in shipped JS: ${what}`);
}

function walk(dir, out = []) {
  for (const e of readdirSync(dir)) {
    const p = join(dir, e);
    if (statSync(p).isDirectory()) walk(p, out); else out.push(p);
  }
  return out;
}

export function checkLinks(dist, base, redirects, report) {
  const files = walk(dist).filter((f) => f.endsWith('.html'));
  const idCache = new Map();
  const ids = (f) => {
    if (!idCache.has(f)) idCache.set(f, new Set([...readFileSync(f, 'utf8').matchAll(/\sid="([^"]+)"/g)].map((m) => m[1])));
    return idCache.get(f);
  };
  for (const f of files) {
    const html = readFileSync(f, 'utf8');
    const rel = relative(dist, f);
    for (const m of html.matchAll(/\s(href|src)="([^"]+)"/g)) {
      let url = m[2].replace(/&amp;/g, '&');
      if (/^(https?:|mailto:)/.test(url)) continue;
      let [path, frag] = url.split('#');
      if (!path) { if (frag && !ids(f).has(frag)) report.error(rel, 0, `link to missing fragment #${frag}`); continue; }
      if (!path.startsWith('/')) { report.error(rel, 0, `relative link not supported by the link check: ${url}`); continue; }
      if (redirects.has(path.replace(/\/$/, ''))) continue;
      let target = join(dist, path);
      if (path.endsWith('/')) target = join(target, 'index.html');
      if (!existsSync(target)) { report.error(rel, 0, `broken link: ${url}`); continue; }
      if (frag && target.endsWith('.html') && !ids(target).has(frag)) report.error(rel, 0, `link to missing fragment: ${url}`);
    }
  }
  void base;
}

export function checkBudgets(assetsDir, report) {
  const css = join(assetsDir, 'course.css');
  const out = {};
  if (existsSync(css)) {
    out.css = statSync(css).size;
    if (out.css > 20 * 1024) report.error('assets/course.css', 0, `CSS is ${(out.css / 1024).toFixed(1)} KB (budget 20 KB)`);
  }
  const rt = ['labs/runtime.js', 'labs/tla-value.js'].map((p) => join(assetsDir, p)).filter(existsSync);
  out.runtimeGz = gzipSync(Buffer.concat(rt.map((p) => readFileSync(p)))).length;
  if (out.runtimeGz > 30 * 1024) report.error('assets/labs', 0, `shared lab runtime is ${(out.runtimeGz / 1024).toFixed(1)} KB gzipped (budget 30 KB)`);
  // Each lab's own module (and the lab stylesheet), reported per file. Every
  // one of them loads on top of the shared runtime, so each must also fit the
  // 30 KB budget together with it.
  const labsDir = join(assetsDir, 'labs');
  out.labModules = existsSync(labsDir) ? readdirSync(labsDir).filter((f) => /\.(js|css)$/.test(f) && !['runtime.js', 'tla-value.js'].includes(f)).sort()
    .map((f) => ({ file: f, gz: gzipSync(readFileSync(join(labsDir, f))).length })) : [];
  for (const m of out.labModules) if (out.runtimeGz + m.gz > 30 * 1024) report.error(`assets/labs/${m.file}`, 0, `runtime plus ${m.file} is ${((out.runtimeGz + m.gz) / 1024).toFixed(1)} KB gzipped (budget 30 KB)`);
  out.models = [];
  const data = join(assetsDir, 'data');
  if (existsSync(data)) {
    for (const f of walk(data).filter((x) => x.endsWith('.json'))) {
      const buf = readFileSync(f);
      const gz = gzipSync(buf).length;
      const rel = relative(assetsDir, f);
      out.models.push({ file: rel, gz });
      if (/\/(cards|course)\.json$/.test(f)) continue;
      if (gz > 150 * 1024) report.error(rel, 0, `lab model is ${(gz / 1024).toFixed(1)} KB gzipped (budget 150 KB)`);
      try { const j = JSON.parse(buf); if (j.states && j.states.length > 2000) report.error(rel, 0, `lab model has ${j.states.length} states (budget 2,000)`); } catch { report.error(rel, 0, 'lab model is not valid JSON'); }
    }
  }
  return out;
}

/* ------------------------------------------------------------------ */
/* Tokens                                                              */
/* ------------------------------------------------------------------ */

function hexRgb(h) {
  const m = /^#([0-9a-f]{6})$/i.exec(h.trim());
  if (!m) return null;
  const n = parseInt(m[1], 16);
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
}
function lum([r, g, b]) {
  const f = (c) => { c /= 255; return c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4; };
  return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b);
}
export function contrast(a, b) {
  const [x, y] = [lum(hexRgb(a)), lum(hexRgb(b))].sort((p, q) => q - p);
  return (x + 0.05) / (y + 0.05);
}
export function hue(hex) {
  const [r, g, b] = hexRgb(hex).map((c) => c / 255);
  const max = Math.max(r, g, b), min = Math.min(r, g, b), d = max - min;
  if (!d) return 0;
  let h = max === r ? ((g - b) / d) % 6 : max === g ? (b - r) / d + 2 : (r - g) / d + 4;
  h *= 60;
  return h < 0 ? h + 360 : h;
}
const hueDist = (a, b) => { const d = Math.abs(hue(a) - hue(b)) % 360; return d > 180 ? 360 - d : d; };

function tokenBlock(css, selectorRx) {
  const m = selectorRx.exec(css);
  if (!m) return null;
  const start = css.indexOf('{', m.index) + 1;
  let depth = 1, j = start;
  while (j < css.length && depth) { if (css[j] === '{') depth++; else if (css[j] === '}') depth--; j++; }
  const body = css.slice(start, j - 1);
  return Object.fromEntries([...body.matchAll(/--([a-z0-9-]+)\s*:\s*(#[0-9a-fA-F]{6})\b/g)].map((x) => [x[1], x[2]]));
}

export const TEXT_PAIRS = [
  ['ink', 'paper'], ['muted', 'paper'], ['accent', 'paper'], ['good', 'paper'], ['bad', 'paper'],
  ['ink', 'wash'], ['muted', 'wash'], ['accent', 'wash'], ['good', 'wash'], ['bad', 'wash'],
  ['ink', 'code'], ['muted', 'code'], ['hl-k', 'code'], ['hl-s', 'code'], ['hl-n', 'code'], ['hl-c', 'code'], ['hl-d', 'code'],
  ['accent-ink', 'accent'], ['ink', 'mark'],
];

export function checkTokens(css, cfg, report) {
  const light = tokenBlock(css, /:root\s*\{/);
  const darkMedia = tokenBlock(css, /:root:not\(\[data-theme="light"\]\)\s*\{/);
  const dark = tokenBlock(css, /:root\[data-theme="dark"\]\s*\{/);
  const out = { pairs: [] };
  if (!light || !dark || !darkMedia) { report.error('assets/course.css', 0, 'token blocks for light, auto-dark and forced-dark themes are required (§9.5)'); return out; }
  for (const [k, v] of Object.entries(dark)) if (darkMedia[k] !== v) report.error('assets/course.css', 0, `dark token --${k} differs between the media-query block and [data-theme="dark"]`);
  const root = { paper: '#FBF8F1', ink: '#1E2227', muted: '#5B616B', rule: '#E2DBCA' };
  const rootDark = { paper: '#0E1116', ink: '#E7E2D7', muted: '#9AA0A8', rule: '#262B33' };
  for (const [k, v] of Object.entries(root)) if ((light[k] || '').toUpperCase() !== v) report.error('assets/course.css', 0, `light token --${k} must be the root site's ${v}`);
  for (const [k, v] of Object.entries(rootDark)) if ((dark[k] || '').toUpperCase() !== v) report.error('assets/course.css', 0, `dark token --${k} must be the root site's ${v}`);
  if ((light.accent || '').toUpperCase() !== cfg.accent.light.toUpperCase()) report.error('assets/course.css', 0, `--accent must be ${cfg.accent.light}`);
  if ((dark.accent || '').toUpperCase() !== cfg.accent.dark.toUpperCase()) report.error('assets/course.css', 0, `dark --accent must be ${cfg.accent.dark}`);
  for (const [theme, t] of [['light', light], ['dark', dark]]) {
    for (const [fg, bg] of TEXT_PAIRS) {
      if (!t[fg] || !t[bg]) { report.error('assets/course.css', 0, `${theme} token --${!t[fg] ? fg : bg} is missing`); continue; }
      const r = contrast(t[fg], t[bg]);
      out.pairs.push({ theme, fg, bg, ratio: r });
      if (r < 4.5) report.error('assets/course.css', 0, `${theme}: --${fg} on --${bg} has contrast ${r.toFixed(2)}:1 (needs 4.5:1)`);
    }
  }
  out.hue = cfg.other_accents.map((o) => ({ other: o, dist: hueDist(cfg.accent.light, o) }));
  for (const h of out.hue) if (h.dist < 35) report.error('assets/course.css', 0, `accent hue is ${h.dist.toFixed(1)}° from ${h.other} (needs 35°)`);
  return out;
}
