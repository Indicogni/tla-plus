// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// The course's own small markdown renderer (AUTHORING.md §7.3, §7.4).
// It accepts only the subset authors may use and reports anything else.
//
//   parseFrontMatter(src)          restricted YAML subset
//   render(md, ctx)                markdown + directives + data blocks + {{…}}
//   splitBeats(body)               lesson body -> [{ name, line, text }]
//   parseCommit / parseCard        data blocks
//
// ctx (all optional except where noted):
//   file           repo path of the source, for messages and relative links
//   line0          line number of md's first line in the file
//   error(msg, line) / warn(msg, line)
//   fact(key, field, {inData})     -> string     ({{fact}})
//   output(key)                    -> html       ({{output}}, :::expected)
//   trace(key)                     -> html       ({{trace}})
//   lesson(id)                     -> { href, title } | null
//   link(href, file)               -> { href } | { repo, exists } | null
//   lab(id, args, line)            -> html       (:::lab)
//   exercises(line)                -> html       (:::exercises)
//   lessonId                       data-lesson on commit blocks
//   highlight(code)                -> html       (```tla)
//   collect                        object that receives commits, cards, fences, directives, allows

import { highlightTla, escapeHtml } from './tla-highlight.mjs';

export { escapeHtml };

/* ------------------------------------------------------------------ */
/* Front matter                                                        */
/* ------------------------------------------------------------------ */

const FM_KEY = /^([a-z_][a-z0-9_]*):(.*)$/;

function fmScalar(raw) {
  const v = raw.trim();
  if (/^".*"$/.test(v) || /^'.*'$/.test(v)) return v.slice(1, -1);
  if (/^-?\d+$/.test(v)) return Number(v);
  return v;
}

/**
 * Parse the restricted front-matter subset: "key: value" lines whose value is a
 * string, an integer or a flow list [a, b]. A trailing " # comment" is dropped.
 * Returns { data, body, bodyLine, errors }.
 */
export function parseFrontMatter(src) {
  const text = String(src).replace(/\r\n?/g, '\n');
  const errors = [];
  if (!text.startsWith('---\n')) return { data: null, body: text, bodyLine: 1, errors };
  const end = text.indexOf('\n---\n', 3);
  const endAtEof = end < 0 && text.endsWith('\n---');
  if (end < 0 && !endAtEof) {
    errors.push({ line: 1, msg: 'front matter is not closed with ---' });
    return { data: null, body: text, bodyLine: 1, errors };
  }
  const block = text.slice(4, end < 0 ? text.length - 4 : end);
  const data = {};
  const lines = block.split('\n');
  lines.forEach((raw, k) => {
    const line = k + 2;
    if (!raw.trim()) return;
    if (/^\s/.test(raw)) { errors.push({ line, msg: 'front matter does not allow nesting or indented lines' }); return; }
    const m = FM_KEY.exec(raw);
    if (!m) { errors.push({ line, msg: `front matter line is not "key: value": ${raw}` }); return; }
    let v = m[2].replace(/\s+#(\s.*)?$/, '').trim();
    if (!v) { errors.push({ line, msg: `front matter key "${m[1]}" has no value` }); return; }
    if (/^[&*!|>{]/.test(v)) { errors.push({ line, msg: `front matter value for "${m[1]}" uses YAML features outside the subset` }); return; }
    if (m[1] in data) { errors.push({ line, msg: `front matter key "${m[1]}" is repeated` }); return; }
    if (v.startsWith('[')) {
      if (!v.endsWith(']')) { errors.push({ line, msg: `flow list for "${m[1]}" is not closed` }); return; }
      const inner = v.slice(1, -1).trim();
      const items = inner ? inner.split(',').map((x) => x.trim()) : [];
      if (items.some((x) => !x || /[[\]{}]/.test(x))) { errors.push({ line, msg: `flow list for "${m[1]}" may hold only scalars` }); return; }
      data[m[1]] = items.map(fmScalar);
    } else data[m[1]] = fmScalar(v);
  });
  const bodyStart = end < 0 ? text.length : end + 5;
  const bodyLine = text.slice(0, bodyStart).split('\n').length;
  return { data, body: text.slice(bodyStart), bodyLine, errors };
}

/* ------------------------------------------------------------------ */
/* Helpers                                                             */
/* ------------------------------------------------------------------ */

export function slugify(s) {
  // GitHub-style heading anchors (used for HINTS.md anchors too).
  return String(s).trim().toLowerCase().replace(/<[^>]+>/g, '').replace(/[^\p{L}\p{N}\s_-]/gu, '').replace(/\s/g, '-');
}

export function stripInline(s) {
  return String(s).replace(/`([^`]*)`/g, '$1').replace(/\*\*?([^*]+)\*\*?/g, '$1').replace(/\[([^\]]*)\]\([^)]*\)/g, '$1');
}

/** Parse directive arguments: positional words and key=value / key="quoted value". */
export function parseArgs(s) {
  const pos = [];
  const kv = {};
  const rx = /([A-Za-z_][\w-]*)=("([^"]*)"|'([^']*)'|(\S+))|"([^"]*)"|(\S+)/g;
  let m;
  while ((m = rx.exec(s || ''))) {
    if (m[1]) kv[m[1]] = m[3] ?? m[4] ?? m[5];
    else pos.push(m[6] ?? m[7]);
  }
  return { pos, kv };
}

const NOOP = () => {};

/* ------------------------------------------------------------------ */
/* Inline                                                              */
/* ------------------------------------------------------------------ */

const ESCAPABLE = '\\`*_{}[]()#+-.!|<>';

function findClose(s, from, tok) {
  for (let j = from; j < s.length; j++) {
    if (s[j] === '\\') { j++; continue; }
    if (s[j] === '`') {
      let k = j; while (s[k] === '`') k++;
      const run = s.slice(j, k);
      const e = s.indexOf(run, k);
      if (e < 0) return -1;
      j = e + run.length - 1;
      continue;
    }
    if (s.startsWith(tok, j)) {
      if (tok === '*' && (s[j + 1] === '*' || s[j - 1] === '*')) { if (s[j + 1] === '*') j++; continue; }
      return j;
    }
  }
  return -1;
}

export function renderInline(s, ctx = {}, line) {
  const err = ctx.error || NOOP;
  let out = '';
  let i = 0;
  while (i < s.length) {
    const c = s[i];
    if (c === '`') {
      let k = i; while (s[k] === '`') k++;
      const run = s.slice(i, k);
      const e = s.indexOf(run, k);
      if (e > 0) {
        let code = s.slice(k, e);
        if (/^ .* $/.test(code) && code.trim()) code = code.slice(1, -1);
        out += `<code>${escapeHtml(code)}</code>`;
        i = e + run.length;
        continue;
      }
      out += escapeHtml(run); i = k; continue;
    }
    if (c === '\\' && ESCAPABLE.includes(s[i + 1] || '\0')) { out += escapeHtml(s[i + 1]); i += 2; continue; }
    if (s.startsWith('{{', i)) {
      const e = s.indexOf('}}', i);
      if (e > 0) { out += substitute(s.slice(i + 2, e), ctx, line, false); i = e + 2; continue; }
    }
    if (s.startsWith('**', i)) {
      const e = findClose(s, i + 2, '**');
      if (e > i + 2) { out += `<strong>${renderInline(s.slice(i + 2, e), ctx, line)}</strong>`; i = e + 2; continue; }
    }
    if (c === '*' && s[i + 1] !== ' ' && s[i + 1] !== '*') {
      const e = findClose(s, i + 1, '*');
      if (e > i + 1) { out += `<em>${renderInline(s.slice(i + 1, e), ctx, line)}</em>`; i = e + 1; continue; }
    }
    if (c === '[') {
      const close = findClose(s, i + 1, ']');
      if (close > 0 && s[close + 1] === '(') {
        const pe = s.indexOf(')', close + 2);
        if (pe > 0) {
          const text = s.slice(i + 1, close);
          const href = s.slice(close + 2, pe).trim();
          out += renderLink(text, href, ctx, line);
          i = pe + 1;
          continue;
        }
      }
    }
    if (s.startsWith('<!--', i)) {
      const e = s.indexOf('-->', i);
      const body = e > 0 ? s.slice(i + 4, e).trim() : '';
      if (e > 0 && /^lint-allow:/.test(body)) {
        if (ctx.collect) (ctx.collect.allows ||= []).push({ line, text: body });
        i = e + 3;
        continue;
      }
    }
    if (c === '<' && /^<\/?[A-Za-z!][^>]*>/.test(s.slice(i))) err('raw HTML is not allowed in lesson markdown', line);
    out += escapeHtml(c);
    i++;
  }
  return out;
}

function renderLink(text, href, ctx, line) {
  const inner = renderInline(text, ctx, line);
  const err = ctx.error || NOOP;
  if (/^https?:\/\//.test(href)) return `<a class="ext" href="${escapeHtml(href)}" rel="noopener noreferrer">${inner}</a>`;
  if (/^mailto:/.test(href)) return `<a href="${escapeHtml(href)}">${inner}</a>`;
  if (href.startsWith('#') || href.startsWith('/learn/tla-plus/')) return `<a href="${escapeHtml(href)}">${inner}</a>`;
  if (href.startsWith('/')) { err(`root-absolute link outside /learn/tla-plus/: ${href}`, line); return inner; }
  const r = ctx.link ? ctx.link(href, ctx.file) : null;
  if (r && r.href) return `<a href="${escapeHtml(r.href)}">${inner}</a>`;
  if (r && r.repo) {
    if (!r.exists) err(`link to a repository path that does not exist: ${href}`, line);
    return `<span class="repolink">${inner} <code class="path" title="in the course repository">${escapeHtml(r.repo)}</code></span>`;
  }
  err(`cannot resolve link: ${href}`, line);
  return inner;
}

function substitute(expr, ctx, line, block) {
  const err = ctx.error || NOOP;
  const parts = expr.trim().split(/\s+/);
  const [kind, key, field] = parts;
  const fail = (msg) => { err(msg, line); return `<span class="subst-missing">[${escapeHtml(expr)}]</span>`; };
  if (kind === 'fact') {
    if (!key || !field || parts.length !== 3) return fail(`{{fact}} needs a key and a field: {{${expr}}}`);
    if (!ctx.fact) return fail('facts are not available here');
    const v = ctx.fact(key, field, { line });
    if (v === null || v === undefined) return `<span class="subst-missing">[${escapeHtml(expr)}]</span>`;
    return `<span class="fact" data-fact="${escapeHtml(key + ' ' + field)}">${escapeHtml(v)}</span>`;
  }
  if (kind === 'lesson') {
    if (!key || parts.length !== 2) return fail(`{{lesson}} needs one lesson ID: {{${expr}}}`);
    const l = ctx.lesson ? ctx.lesson(key, { line }) : null;
    if (!l) return fail(`unknown lesson in {{lesson ${key}}}`);
    return `<a class="lesson-ref" href="${escapeHtml(l.href)}"><span class="lid">${escapeHtml(key)}</span> ${escapeHtml(l.title)}</a>`;
  }
  if (kind === 'output' || kind === 'trace') {
    if (!key || parts.length !== 2) return fail(`{{${kind}}} needs one key`);
    if (!block) return fail(`{{${kind}}} must stand on its own line`);
    const f = ctx[kind];
    if (!f) return fail(`${kind} is not available here`);
    return f(key, { line }) ?? '';
  }
  return fail(`unknown substitution {{${expr}}}`);
}

/** Replace {{fact …}} inside data blocks with the plain value. */
function substituteData(s, ctx, line) {
  return s.replace(/\{\{\s*fact\s+(\S+)\s+(\S+)\s*\}\}/g, (all, key, field) => {
    const v = ctx.fact ? ctx.fact(key, field, { line, raw: true }) : null;
    return v === null || v === undefined ? all : String(v);
  });
}

/* ------------------------------------------------------------------ */
/* Data blocks                                                         */
/* ------------------------------------------------------------------ */

function dataLines(text, line0) {
  return text.split('\n').map((raw, k) => ({ raw, line: line0 + k }))
    .filter((l) => l.raw.trim() && !/^\s*#/.test(l.raw))
    .map((l) => {
      const m = /^([a-z_]+):\s?(.*)$/.exec(l.raw.replace(/\s{2,}#\s.*$/, '').trimEnd());
      return m ? { key: m[1], value: m[2].trim(), line: l.line } : { key: null, value: l.raw, line: l.line };
    });
}

const splitBar = (v) => v.split(/\s\|\s/).map((x) => x.trim());

export const BANDS = ['exact', 'close', 'low', 'high', 'other'];

export function parseCommit(text, line0, err = NOOP) {
  const c = { id: null, kind: null, prompt: null, choices: [], feedback: {}, answer: null, bands: {}, line: line0 };
  for (const l of dataLines(text, line0)) {
    if (!l.key) { err(`commit block line is not "key: value": ${l.value}`, l.line); continue; }
    switch (l.key) {
      case 'id': case 'kind': case 'prompt': case 'answer':
        if (c[l.key] !== null) err(`commit key "${l.key}" is repeated`, l.line);
        c[l.key] = l.value; break;
      case 'choice': {
        const [key, label, ...flags] = splitBar(l.value);
        const ch = { key, label, correct: false, misc: null, line: l.line };
        for (const f of flags) {
          if (f === 'correct') ch.correct = true;
          else if (f.startsWith('misc=')) ch.misc = f.slice(5);
          else err(`unknown choice flag "${f}"`, l.line);
        }
        if (!key || !label) err('choice needs "key | text"', l.line);
        c.choices.push(ch); break;
      }
      case 'feedback': {
        const [key, ...rest] = splitBar(l.value);
        if (!key || !rest.length) err('feedback needs "key | text"', l.line);
        c.feedback[key] = rest.join(' | '); break;
      }
      case 'band': {
        const [name, text2, ...flags] = splitBar(l.value);
        const b = { text: text2 || '', misc: null, line: l.line };
        for (const f of flags) {
          if (f.startsWith('misc=')) b.misc = f.slice(5);
          else err(`unknown band flag "${f}"`, l.line);
        }
        if (!BANDS.includes(name)) err(`unknown band "${name}" (use ${BANDS.join(', ')})`, l.line);
        c.bands[name] = b; break;
      }
      default: err(`unknown commit key "${l.key}"`, l.line);
    }
  }
  return c;
}

export function parseCard(text, line0, err = NOOP) {
  const c = { id: null, q: null, a: null, line: line0 };
  for (const l of dataLines(text, line0)) {
    if (!l.key || !['id', 'q', 'a'].includes(l.key)) { err(`card block allows only id, q and a: ${l.value}`, l.line); continue; }
    if (c[l.key] !== null) err(`card key "${l.key}" is repeated`, l.line);
    c[l.key] = l.value;
  }
  return c;
}

const BAND_LABEL = { exact: 'Exactly right', close: 'Within 10 %', low: 'Under by more than half', high: 'More than double', other: 'Anything else' };

function renderCommit(c, ctx) {
  const id = escapeHtml(c.id || 'x');
  const attrs = [`class="commit"`, `id="commit-${id}"`, `data-commit="${id}"`, `data-kind="${escapeHtml(c.kind || '')}"`];
  if (ctx.lessonId) attrs.push(`data-lesson="${escapeHtml(ctx.lessonId)}"`);
  const inl = (s) => renderInline(s || '', ctx, c.line);
  let body = '';
  let answers = '';
  if (c.kind === 'choice') {
    const letters = 'ABCDEFGHIJ';
    body = `<ol class="choices">` + c.choices.map((ch, k) =>
      `<li data-choice="${escapeHtml(ch.key)}"${ch.correct ? ' data-correct=""' : ''}${ch.misc ? ` data-misc="${escapeHtml(ch.misc)}"` : ''}>` +
      `<span class="ck" aria-hidden="true">${letters[k] || k + 1}</span><span class="ct">${inl(ch.label)}</span></li>`).join('') + `</ol>`;
    const right = c.choices.findIndex((ch) => ch.correct);
    answers = `<p class="answer-line"><span class="lbl">Answer</span> ${right >= 0 ? `<span class="ck" aria-hidden="true">${letters[right]}</span> ${inl(c.choices[right].label)}` : ''}</p>` +
      `<dl class="feedback">` + c.choices.map((ch, k) => {
        const fb = ch.correct ? (c.feedback[ch.key] || '') : c.feedback[ch.key];
        if (!fb) return '';
        return `<div data-for="${escapeHtml(ch.key)}"><dt>If you picked ${letters[k]}</dt><dd>${inl(fb)}</dd></div>`;
      }).join('') + `</dl>`;
  } else if (c.kind === 'number') {
    attrs.push(`data-answer="${escapeHtml(c.answer ?? '')}"`);
    body = `<p class="numhint">Your answer is a whole number.</p>`;
    answers = `<p class="answer-line"><span class="lbl">Answer</span> <span class="fact">${escapeHtml(c.answer ?? '')}</span></p>` +
      `<dl class="feedback">` + BANDS.filter((b) => c.bands[b]).map((b) =>
        `<div data-for="${b}"><dt>${BAND_LABEL[b]}</dt><dd>${inl(c.bands[b].text)}</dd></div>`).join('') + `</dl>`;
  }
  return `<div ${attrs.join(' ')}>` +
    `<p class="kicker"><span>Commit</span> <span class="cid">${id}</span></p>` +
    `<p class="prompt">${inl(c.prompt)}</p>${body}` +
    `<div class="commit-answers" data-answers="${id}">${answers}</div></div>`;
}

/* ------------------------------------------------------------------ */
/* Directives                                                          */
/* ------------------------------------------------------------------ */

export const DIRECTIVES = ['reveal', 'fold', 'math', 'tlc', 'did-not-show', 'lying', 'doesnt-buy', 'lab', 'exercises', 'expected'];
const SELF_CLOSING = new Set(['exercises', 'expected']);

const CALLOUT = {
  math: { label: 'Math', glyph: '∀', cls: 'callout math' },
  tlc: { label: 'TLC', glyph: '▸', cls: 'callout tlc' },
  'did-not-show': { label: 'What this run did not show', glyph: '◌', cls: 'callout dns' },
  lying: { label: 'TLC is lying to you', glyph: '!', cls: 'callout lying' },
  'doesnt-buy': { label: 'What this doesn’t buy you', glyph: '−', cls: 'callout buy' },
};

function renderSource(src, ctx, line) {
  if (!src) return '';
  if (/^https?:\/\//.test(src)) {
    return `<p class="src"><span class="lbl">Source</span> <a class="ext" href="${escapeHtml(src)}" rel="noopener noreferrer">${escapeHtml(src.replace(/^https?:\/\//, ''))}</a></p>`;
  }
  const r = ctx.link ? ctx.link(src, ctx.file, { root: true }) : null;
  if (r && r.href) return `<p class="src"><span class="lbl">Source</span> <a href="${escapeHtml(r.href)}">${escapeHtml(src)}</a></p>`;
  if (r && r.repo && !r.exists) (ctx.error || NOOP)(`src= path does not exist in the repository: ${src}`, line);
  return `<p class="src"><span class="lbl">Source</span> <code class="path" title="in the course repository">${escapeHtml(r?.repo || src)}</code></p>`;
}

function renderDirective(name, argStr, bodyLines, line, ctx) {
  const err = ctx.error || NOOP;
  const { pos, kv } = parseArgs(argStr);
  const col = ctx.collect;
  if (col) (col.directives ||= []).push({ name, args: { pos, kv }, raw: argStr || '', line, body: bodyLines.join('\n') });
  const inner = () => renderBlocks(bodyLines, { ...ctx, line0: line + 1, inDirective: name });
  switch (name) {
    case 'reveal': {
      const id = pos[0];
      if (!id) err(':::reveal needs a commit id', line);
      const rid = escapeHtml(id || 'x');
      return `<section class="reveal" id="reveal-${rid}" data-reveal-for="${rid}" aria-labelledby="reveal-${rid}-h">` +
        `<h3 class="reveal-h" id="reveal-${rid}-h" tabindex="-1"><span class="lbl">Reveal</span> for commit ${rid}</h3>${inner()}</section>`;
    }
    case 'fold': {
      const title = (argStr || '').trim();
      if (!title) err(':::fold needs a title', line);
      const m = /^(Write something before opening)\s*:?\s*(.*)$/.exec(title);
      const sum = m ? `<span class="fold-k">${m[1]}</span><span class="fold-q">${renderInline(m[2], ctx, line)}</span>`
        : `<span class="fold-q">${renderInline(title, ctx, line)}</span>`;
      return `<details class="fold"><summary>${sum}</summary><div class="fold-body">${inner()}</div></details>`;
    }
    case 'math': case 'tlc': case 'did-not-show': case 'lying': case 'doesnt-buy': {
      const k = CALLOUT[name];
      if ((name === 'math' || name === 'tlc') && !kv.src) err(`:::${name} needs src=<path or URL>`, line);
      return `<aside class="${k.cls}"><p class="callout-h"><span class="g" aria-hidden="true">${k.glyph}</span>${k.label}</p>` +
        `${inner()}${renderSource(kv.src, ctx, line)}</aside>`;
    }
    case 'lab': {
      if (!ctx.lab) { err('labs are not available here', line); return ''; }
      return ctx.lab(pos[0], kv, line) || '';
    }
    case 'exercises':
      if (!ctx.exercises) { err('exercise cards are not available here', line); return ''; }
      return ctx.exercises(line) || '';
    case 'expected': {
      if (!pos[0]) { err(':::expected needs a fact key', line); return ''; }
      if (!ctx.output) { err('generated output is not available here', line); return ''; }
      return ctx.output(pos[0], { line, expected: true }) || '';
    }
    default:
      err(`unknown directive :::${name}`, line);
      return '';
  }
}

/* ------------------------------------------------------------------ */
/* Blocks                                                              */
/* ------------------------------------------------------------------ */

const RX = {
  fence: /^(`{3,}|~{3,})\s*([^\s`]*)\s*(.*)$/,
  dirOpen: /^:::([a-z][a-z-]*)(?:\s+(.*))?$/,
  dirClose: /^:::\s*$/,
  heading: /^(#{1,6})\s+(.*?)\s*#*\s*$/,
  blockSub: /^\{\{\s*(output|trace)\s+(\S+)\s*\}\}$/,
  bullet: /^([-*])\s+(.*)$/,
  ordered: /^(\d{1,3})[.)]\s+(.*)$/,
  nested: /^\s{2,}([-*]|\d+[.)])\s+/,
  quote: /^>\s?(.*)$/,
  tableSep: /^\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)*\|?\s*$/,
  comment: /^<!--/,
  hr: /^(\*\s*){3,}$|^(-\s*){3,}$|^(_\s*){3,}$/,
};

function isBlockStart(line) {
  return RX.fence.test(line) || RX.dirOpen.test(line) || RX.dirClose.test(line) || RX.heading.test(line) ||
    RX.bullet.test(line) || RX.ordered.test(line) || RX.quote.test(line) || RX.comment.test(line) || RX.blockSub.test(line);
}

function splitRow(row) {
  let r = row.trim();
  if (r.startsWith('|')) r = r.slice(1);
  if (r.endsWith('|') && !r.endsWith('\\|')) r = r.slice(0, -1);
  const cells = [];
  let cur = '', code = false;
  for (let k = 0; k < r.length; k++) {
    const ch = r[k];
    if (ch === '`') code = !code;
    if (ch === '\\' && r[k + 1] === '|') { cur += '|'; k++; continue; }
    if (ch === '|' && !code) { cells.push(cur.trim()); cur = ''; continue; }
    cur += ch;
  }
  cells.push(cur.trim());
  return cells;
}

function renderBlocks(lines, ctx) {
  const err = ctx.error || NOOP;
  const line0 = ctx.line0 || 1;
  const col = ctx.collect;
  let out = '';
  let i = 0;
  const L = (k) => line0 + k;
  while (i < lines.length) {
    const line = lines[i];
    if (!line.trim()) { i++; continue; }

    // HTML comments: SPDX and lint-allow markers only.
    if (RX.comment.test(line)) {
      let j = i, text = line;
      while (!text.includes('-->') && j + 1 < lines.length) text += '\n' + lines[++j];
      const body = text.replace(/^<!--/, '').replace(/-->[\s\S]*$/, '').trim();
      if (/^lint-allow:/.test(body)) { if (col) (col.allows ||= []).push({ line: L(i), text: body }); }
      else if (!/^SPDX-License-Identifier:/.test(body)) err('HTML comments other than SPDX and lint-allow markers are not allowed', L(i));
      i = j + 1;
      continue;
    }

    // Fenced code and data blocks
    let m = RX.fence.exec(line);
    if (m) {
      const fence = m[1];
      const lang = m[2] || '';
      const info = parseArgs(m[3]);
      const start = i;
      const body = [];
      i++;
      const closeRx = new RegExp(`^\\${fence[0]}{${fence.length},}\\s*$`);
      while (i < lines.length && !closeRx.test(lines[i])) body.push(lines[i++]);
      if (i >= lines.length) err('code fence is not closed', L(start));
      i++;
      const code = body.join('\n');
      if (lang === 'commit') {
        const c = parseCommit(substituteData(code, ctx, L(start)), L(start) + 1, err);
        if (col) (col.commits ||= []).push(c);
        out += renderCommit(c, ctx);
      } else if (lang === 'card') {
        const c = parseCard(code, L(start) + 1, err);
        if (col) (col.cards ||= []).push(c);
      } else {
        if (col) (col.fences ||= []).push({ lang, src: info.kv.src || null, code, line: L(start) });
        if (lang && !['tla', 'cfg', 'sh', 'text'].includes(lang)) err(`code fence language "${lang}" is not one of tla, cfg, sh, text, commit, card`, L(start));
        if (!lang) err('code fence needs a language (tla, cfg, sh or text)', L(start));
        const isTla = lang === 'tla';
        const text = isTla || lang === 'cfg' ? code : substituteData(code, ctx, L(start));
        const html = isTla ? (ctx.highlight || highlightTla)(text) : escapeHtml(text);
        const label = { tla: 'TLA+', cfg: 'cfg', sh: 'shell', text: 'output' }[lang] || lang;
        const src = info.kv.src ? `<span class="code-src">${escapeHtml(info.kv.src)}</span>` : '';
        out += `<div class="code" data-lang="${escapeHtml(lang)}"><div class="codebar"><span class="code-lang">${label}</span>${src}` +
          `<button type="button" class="copy" hidden>Copy</button></div>` +
          `<pre tabindex="0" data-ascii="${escapeHtml(text)}"><code>${html}</code></pre></div>`;
      }
      continue;
    }

    // Directives
    m = RX.dirOpen.exec(line);
    if (m) {
      const name = m[1];
      if (ctx.inDirective) err(`directives never nest (:::${name} inside :::${ctx.inDirective})`, L(i));
      if (!DIRECTIVES.includes(name)) err(`unknown directive :::${name}`, L(i));
      if (SELF_CLOSING.has(name)) { out += renderDirective(name, m[2], [], L(i), ctx); i++; continue; }
      const start = i;
      const body = [];
      i++;
      let fenced = null;
      while (i < lines.length) {
        const f = RX.fence.exec(lines[i]);
        if (f && !fenced) fenced = f[1]; else if (fenced && lines[i].startsWith(fenced)) fenced = null;
        if (!fenced && RX.dirClose.test(lines[i])) break;
        if (!fenced && RX.dirOpen.test(lines[i])) err(`directives never nest (:::${RX.dirOpen.exec(lines[i])[1]} inside :::${name})`, L(i));
        body.push(lines[i++]);
      }
      if (i >= lines.length) err(`:::${name} is not closed with :::`, L(start));
      i++;
      out += renderDirective(name, m[2], body, L(start), ctx);
      continue;
    }
    if (RX.dirClose.test(line)) { err('stray ::: with no open directive', L(i)); i++; continue; }

    // Headings
    m = RX.heading.exec(line);
    if (m) {
      const level = m[1].length;
      if (level < 2 || level > 4) err(`only ## to #### headings are allowed (found ${'#'.repeat(level)})`, L(i));
      const lv = Math.min(4, Math.max(2, level));
      const id = slugify(stripInline(m[2]));
      out += `<h${lv} id="${escapeHtml((ctx.idPrefix || '') + id)}">${renderInline(m[2], ctx, L(i))}</h${lv}>`;
      i++;
      continue;
    }

    // Block substitutions
    m = RX.blockSub.exec(line.trim());
    if (m) { out += substitute(`${m[1]} ${m[2]}`, ctx, L(i), true); i++; continue; }

    if (RX.hr.test(line.trim())) { err('horizontal rules are not part of the markdown subset', L(i)); i++; continue; }

    // Tables
    if (line.trim().startsWith('|') && i + 1 < lines.length && RX.tableSep.test(lines[i + 1].trim())) {
      const head = splitRow(line);
      const align = splitRow(lines[i + 1]).map((c) => (/^:-+:$/.test(c) ? 'c' : /-+:$/.test(c) ? 'r' : ''));
      const start = i;
      i += 2;
      const rows = [];
      while (i < lines.length && lines[i].trim().startsWith('|')) rows.push(splitRow(lines[i++]));
      const cell = (tag, c, k) => `<${tag}${align[k] ? ` class="a${align[k]}"` : ''}>${renderInline(c, ctx, L(start))}</${tag}>`;
      out += `<div class="table-wrap"><table><thead><tr>${head.map((c, k) => cell('th', c, k)).join('')}</tr></thead><tbody>` +
        rows.map((r) => `<tr>${r.map((c, k) => cell('td', c, k)).join('')}</tr>`).join('') + `</tbody></table></div>`;
      continue;
    }

    // Blockquotes
    if (RX.quote.test(line)) {
      const start = i;
      const body = [];
      while (i < lines.length && RX.quote.test(lines[i])) body.push(RX.quote.exec(lines[i++])[1]);
      out += `<blockquote>${renderBlocks(body, { ...ctx, line0: L(start) })}</blockquote>`;
      continue;
    }

    // Lists (one level deep)
    const bm = RX.bullet.exec(line), om = RX.ordered.exec(line);
    if (bm || om) {
      const ordered = !!om;
      const rx = ordered ? RX.ordered : RX.bullet;
      const items = [];
      const startNum = ordered ? Number(om[1]) : 1;
      const start = i;
      while (i < lines.length) {
        const l = lines[i];
        const im = rx.exec(l);
        if (im) { items.push({ text: im[2], line: L(i) }); i++; continue; }
        if (!l.trim()) {
          // A blank line continues the list only if another item follows.
          if (i + 1 < lines.length && rx.test(lines[i + 1])) { i++; continue; }
          break;
        }
        if (RX.nested.test(l)) { err('lists may be only one level deep', L(i)); i++; continue; }
        if (/^\s+\S/.test(l) && items.length) { items[items.length - 1].text += ' ' + l.trim(); i++; continue; }
        if (isBlockStart(l)) break;
        if (items.length) { items[items.length - 1].text += ' ' + l.trim(); i++; continue; }
        break;
      }
      const tag = ordered ? 'ol' : 'ul';
      const st = ordered && startNum !== 1 ? ` start="${startNum}"` : '';
      out += `<${tag}${st}>` + items.map((it) => `<li>${renderInline(it.text, ctx, it.line)}</li>`).join('') + `</${tag}>`;
      void start;
      continue;
    }

    // Paragraph
    const start = i;
    const para = [];
    while (i < lines.length && lines[i].trim() && !(para.length && isBlockStart(lines[i])) &&
      !(lines[i].trim().startsWith('|') && i + 1 < lines.length && RX.tableSep.test(lines[i + 1].trim()))) {
      para.push(lines[i].trim());
      i++;
    }
    out += `<p>${renderInline(para.join(' '), ctx, L(start))}</p>`;
  }
  return out;
}

/** Render markdown (subset + directives + data blocks + substitutions) to HTML. */
export function render(md, ctx = {}) {
  const lines = String(md).replace(/\r\n?/g, '\n').split('\n');
  return renderBlocks(lines, { ...ctx, line0: ctx.line0 || 1 });
}

/* ------------------------------------------------------------------ */
/* Lessons                                                             */
/* ------------------------------------------------------------------ */

export const BEATS = ['RECALL', 'COMMIT', 'LAB', 'REASON', 'IN YOUR EDITOR', 'PRACTICE', 'EXPLAIN IT', 'YOUR SYSTEM', 'CARDS'];

/** Split a lesson body on its "## BEAT" headings. Fenced code is respected. */
export function splitBeats(body, line0 = 1) {
  const lines = String(body).replace(/\r\n?/g, '\n').split('\n');
  const beats = [];
  let pre = { name: null, line: line0, lines: [] };
  let cur = pre;
  let fence = null;
  lines.forEach((l, k) => {
    const f = /^(`{3,}|~{3,})/.exec(l);
    if (f && !fence) fence = f[1]; else if (fence && l.startsWith(fence) && !l.slice(fence.length).trim()) fence = null;
    const m = !fence && /^##\s+(.+?)\s*$/.exec(l);
    if (m) { cur = { name: m[1], line: line0 + k, lines: [] }; beats.push(cur); return; }
    cur.lines.push(l);
  });
  return { pre: { ...pre, text: pre.lines.join('\n') }, beats: beats.map((b) => ({ name: b.name, line: b.line, text: b.lines.join('\n') })) };
}
