#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Tier A lab data (AUTHORING.md §7.11).
//
//   convert({ dot, trace, ... })  TLC "-dump dot,actionlabels" text plus an
//                                 optional "-dumpTrace json" object -> lab JSON
//   renderStatic(data)            the no-JS view: an SVG snapshot, a state
//                                 table and the trace as an ordered list
//   checkBudget(data)             <= 2,000 states and <= 150 KB gzipped
//
// CLI (used by `./tla labs`):
//   node site/lib/labgen.mjs --lab trace-theater --key 03-meet-tlc/specs/KitchenMeasures \
//     --variant base --jar fdffef24 --dot raw.dot [--trace raw.json] \
//     [--verdict invariant:NeverFive:false] --out labs/data/trace-theater/03-meet-tlc/specs/KitchenMeasures.json

import { gzipSync } from 'node:zlib';
import { parseState, unescapeDot, formatValue, toTlcJson, canonicalTlcJson } from './tla-value.mjs';
import { escapeHtml } from './tla-highlight.mjs';
import * as sgCore from '../assets/labs/state-graph-core.js';

export const MAX_STATES = 2000;
export const MAX_GZIP = 150 * 1024;
export const MARK = 'lab_bad_';

/* ------------------------------------------------------------------ */
/* Conversion                                                          */
/* ------------------------------------------------------------------ */

function parseDot(text) {
  const nodes = new Map(); // fp -> { fp, label, init }
  const order = [];
  const edges = [];
  const touch = (fp) => { if (!nodes.has(fp)) { nodes.set(fp, { fp, label: null, init: false }); order.push(fp); } return nodes.get(fp); };
  const attr = (s, name) => {
    const m = new RegExp(`(?:^|[,\\[\\s])${name}\\s*=\\s*"((?:[^"\\\\]|\\\\.)*)"`).exec(s);
    return m ? unescapeDot(m[1]) : null;
  };
  for (const raw of text.split('\n')) {
    const line = raw.trim();
    let m = /^(-?\d+)\s*->\s*(-?\d+)\s*\[(.*)\];?$/.exec(line);
    if (m) {
      touch(m[1]); touch(m[2]);
      edges.push({ from: m[1], to: m[2], action: attr(m[3], 'label') || '' });
      continue;
    }
    m = /^(-?\d+)\s*\[(.*)\];?$/.exec(line);
    if (m) {
      const n = touch(m[1]);
      n.label = attr(m[2], 'label');
      if (/style\s*=\s*"?filled/.test(m[2])) n.init = true;
    }
  }
  return { nodes, order, edges };
}

/**
 * Convert TLC dumps into the lab schema.
 * @param {object} o { lab, key, variant, jar, dot (string), trace (parsed JSON, optional), verdict (object, optional) }
 */
export function convert(o) {
  const { nodes, order, edges } = parseDot(o.dot);
  // Initial states first, then order of first appearance (deterministic with -workers 1).
  const fps = [...order.filter((f) => nodes.get(f).init), ...order.filter((f) => !nodes.get(f).init)];
  const idOf = new Map(fps.map((f, k) => [f, k + 1]));
  let vars = null;
  // Marks: a cfg can add an ALIAS whose record keeps every variable and adds
  // boolean fields named lab_bad_<Name> (for example lab_bad_LostUpdate |-> LostUpdate).
  // TLC evaluates them in every state it dumps; they become data.bad, never variables.
  const bad = {};
  const states = fps.map((fp) => {
    const n = nodes.get(fp);
    if (n.label === null) throw new Error(`state ${fp} has no label in the dot dump`);
    const v = parseState(n.label);
    for (const k of Object.keys(v).filter((x) => x.startsWith(MARK))) {
      if (typeof v[k] !== 'boolean') throw new Error(`${k} must be TRUE or FALSE in every state (state ${fp} has ${formatValue(v[k])})`);
      const name = k.slice(MARK.length);
      bad[name] ||= [];
      if (v[k]) bad[name].push(idOf.get(fp));
      delete v[k];
    }
    if (!vars) vars = Object.keys(v);
    return { id: idOf.get(fp), v };
  });
  const seen = new Set();
  const outEdges = [];
  for (const e of edges) {
    const k = `${e.from}|${e.to}|${e.action}`;
    if (seen.has(k)) continue;
    seen.add(k);
    outEdges.push({ from: idOf.get(e.from), to: idOf.get(e.to), action: e.action });
  }
  const data = {
    lab: o.lab, key: o.key, variant: o.variant || 'base', jar: o.jar,
    vars: (o.trace?.vars || vars || []).filter((v) => !v.startsWith(MARK)),
    init: fps.filter((f) => nodes.get(f).init).map((f) => idOf.get(f)),
    states, edges: outEdges,
  };
  if (o.verdict) data.verdict = o.verdict;
  if (Object.keys(bad).length) data.bad = bad;
  if (o.trace?.counterexample) Object.assign(data, matchTrace(data, o.trace.counterexample));
  return data;
}

/** Map a -dumpTrace json counterexample onto graph state ids. */
function matchTrace(data, cx) {
  const byCanon = new Map();
  for (const s of data.states) {
    const c = canonicalTlcJson(Object.fromEntries(Object.entries(s.v).map(([k, x]) => [k, toTlcJson(x)])));
    if (!byCanon.has(c)) byCanon.set(c, []);
    byCanon.get(c).push(s.id);
  }
  const find = (st, from) => {
    const ids = byCanon.get(canonicalTlcJson(st)) || [];
    if (from === undefined) return ids.find((id) => data.init.includes(id)) ?? ids[0];
    const succ = new Set(data.edges.filter((e) => e.from === from).map((e) => e.to));
    return ids.find((id) => succ.has(id)) ?? ids[0];
  };
  const list = cx.state || [];
  const trace = [];
  let prev;
  for (const [, raw] of list) {
    // An ALIAS shapes the dumped trace too: drop its mark fields before matching.
    const st = Object.fromEntries(Object.entries(raw).filter(([k]) => !k.startsWith(MARK)));
    const id = find(st, prev);
    if (id === undefined) throw new Error('trace state not found in the state graph');
    trace.push(id);
    prev = id;
  }
  const out = { trace };
  const acts = cx.action || [];
  const last = acts[acts.length - 1];
  if (last && list.length) {
    const toIdx = last[2][0];
    const fromIdx = last[0][0];
    if (toIdx <= fromIdx) out.loopTo = trace[toIdx - 1];
  }
  return out;
}

export function checkBudget(data) {
  const problems = [];
  if (data.states.length > MAX_STATES) problems.push(`${data.states.length} states exceeds the ${MAX_STATES}-state budget`);
  const gz = gzipSync(JSON.stringify(data)).length;
  if (gz > MAX_GZIP) problems.push(`${(gz / 1024).toFixed(1)} KB gzipped exceeds the 150 KB budget`);
  return { gz, problems };
}

/* ------------------------------------------------------------------ */
/* Static rendering (no JS)                                            */
/* ------------------------------------------------------------------ */

const fmt = (v) => { try { return formatValue(v); } catch { return JSON.stringify(v); } };
const short = (s, n) => (s.length > n ? s.slice(0, n - 1) + '…' : s);

function bfsLayers(data) {
  const depth = new Map();
  const q = [];
  for (const id of data.init) { depth.set(id, 0); q.push(id); }
  const adj = new Map();
  for (const e of data.edges) { if (!adj.has(e.from)) adj.set(e.from, []); adj.get(e.from).push(e.to); }
  while (q.length) {
    const id = q.shift();
    for (const t of adj.get(id) || []) if (!depth.has(t)) { depth.set(t, depth.get(id) + 1); q.push(t); }
  }
  for (const s of data.states) if (!depth.has(s.id)) depth.set(s.id, 0);
  return depth;
}

function svgGraph(data, title, uid) {
  const depth = bfsLayers(data);
  const layers = [];
  for (const s of data.states) (layers[depth.get(s.id)] ||= []).push(s.id);
  const W = 64, H = 30, GX = 22, GY = 46, PAD = 16;
  const widest = Math.max(...layers.map((l) => l.length));
  const width = PAD * 2 + widest * W + (widest - 1) * GX;
  const height = PAD * 2 + layers.length * H + (layers.length - 1) * GY;
  const pos = new Map();
  layers.forEach((ids, r) => {
    const rowW = ids.length * W + (ids.length - 1) * GX;
    const x0 = (width - rowW) / 2;
    ids.forEach((id, k) => pos.set(id, { x: x0 + k * (W + GX), y: PAD + r * (H + GY) }));
  });
  const onTrace = new Set(data.trace || []);
  const traceEdge = new Set();
  (data.trace || []).forEach((id, k, t) => { if (k) traceEdge.add(`${t[k - 1]}>${id}`); });
  if (data.loopTo !== undefined && data.trace?.length) traceEdge.add(`${data.trace[data.trace.length - 1]}>${data.loopTo}`);
  let edges = '';
  const drawn = new Set();
  for (const e of data.edges) {
    if (e.from === e.to) continue; // self-loops are listed in the table
    const k = `${e.from}>${e.to}`;
    if (drawn.has(k)) continue;
    drawn.add(k);
    const a = pos.get(e.from), b = pos.get(e.to);
    const x1 = a.x + W / 2, x2 = b.x + W / 2;
    const down = b.y > a.y;
    const y1 = down ? a.y + H : a.y, y2 = down ? b.y : b.y + H;
    const cls = traceEdge.has(k) ? 'e on' : 'e';
    if (b.y === a.y || !down) {
      const bend = (b.y === a.y ? -28 : -36);
      const ya = a.y + (b.y === a.y ? 0 : 0), yb = b.y + (b.y === a.y ? 0 : H);
      edges += `<path class="${cls}" d="M${x1},${ya} C${x1 + bend},${ya - 30} ${x2 + bend},${yb + (b.y === a.y ? -30 : 30)} ${x2},${yb}" marker-end="url(#ah-${uid})"/>`;
    } else {
      edges += `<path class="${cls}" d="M${x1},${y1} L${x2},${y2 - 2}" marker-end="url(#ah-${uid})"/>`;
    }
  }
  let nodes = '';
  const bad = badSet(data);
  for (const s of data.states) {
    const p = pos.get(s.id);
    const cls = ['n', data.init.includes(s.id) ? 'init' : '', onTrace.has(s.id) ? 'on' : '', bad.has(s.id) ? 'bad' : ''].filter(Boolean).join(' ');
    nodes += `<g class="${cls}"><rect x="${p.x}" y="${p.y}" width="${W}" height="${H}" rx="${bad.has(s.id) ? 0 : 6}"/>` +
      `<text x="${p.x + W / 2}" y="${p.y + H / 2 + 4}">${onTrace.has(s.id) ? '● ' : ''}${bad.has(s.id) ? '✗ ' : ''}${s.id}</text></g>`;
  }
  return `<svg class="lab-svg" viewBox="0 0 ${width} ${height}" role="img" aria-label="${escapeHtml(title)}" preserveAspectRatio="xMidYMin meet">` +
    `<defs><marker id="ah-${uid}" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">` +
    `<path class="ah" d="M0,0 L10,5 L0,10 z"/></marker></defs>${edges}${nodes}</svg>`;
}

function svgHistogram(data, title) {
  const depth = bfsLayers(data);
  const counts = [];
  for (const s of data.states) counts[depth.get(s.id)] = (counts[depth.get(s.id)] || 0) + 1;
  const onTraceDepth = new Set((data.trace || []).map((id) => depth.get(id)));
  const max = Math.max(...counts);
  const BW = 18, G = 6, H = 120, PAD = 18;
  const width = PAD * 2 + counts.length * (BW + G);
  let bars = '';
  counts.forEach((c, k) => {
    const h = Math.max(2, Math.round((c / max) * H));
    bars += `<rect class="bar${onTraceDepth.has(k) ? ' on' : ''}" x="${PAD + k * (BW + G)}" y="${PAD + H - h}" width="${BW}" height="${h}"/>`;
  });
  return `<svg class="lab-svg" viewBox="0 0 ${width} ${H + PAD * 2 + 14}" role="img" aria-label="${escapeHtml(title)}">` +
    `${bars}<text class="axis" x="${PAD}" y="${H + PAD * 2 + 8}">states per BFS level, level 1 on the left</text></svg>`;
}

/** States TLC marked bad through a lab_bad_<Name> ALIAS field. */
function badSet(data) {
  return new Set(Object.values(data.bad || {}).flat());
}

/** Changed-variable summary for one step. */
export function changed(prev, cur) {
  return Object.keys(cur).filter((k) => !prev || fmt(prev[k]) !== fmt(cur[k]));
}

export function renderTraceList(data) {
  if (!data.trace?.length) return '';
  const byId = new Map(data.states.map((s) => [s.id, s]));
  const actionFor = (a, b) => data.edges.find((e) => e.from === a && e.to === b)?.action || '';
  let prev = null;
  const items = data.trace.map((id, k) => {
    const s = byId.get(id);
    const ch = changed(prev, s.v);
    const act = k === 0 ? 'Initial state' : actionFor(data.trace[k - 1], id);
    const vals = (k === 0 ? Object.keys(s.v) : ch).map((v) =>
      `<span class="tv"><span class="tk">${escapeHtml(v)}</span> ${k && prev ? `${escapeHtml(short(fmt(prev[v]), 60))} <span aria-hidden="true">→</span><span class="vh">becomes</span> ` : '= '}${escapeHtml(short(fmt(s.v[v]), 60))}</span>`).join(' ');
    prev = s.v;
    return `<li><span class="ts">State ${k + 1}</span> <span class="ta">${escapeHtml(act)}</span> ${vals || '<span class="tv muted">no variable changed (stuttering)</span>'}</li>`;
  });
  if (data.loopTo !== undefined) {
    const last = data.trace[data.trace.length - 1];
    const stutter = last === data.loopTo;
    items.push(`<li class="loop"><span class="ts">Loop</span> ${stutter ? 'stutters forever in' : 'back to'} state ${data.trace.indexOf(data.loopTo) + 1}</li>`);
  }
  return `<ol class="trace-list">${items.join('')}</ol>`;
}

export function renderTable(data, { maxRows = 2000 } = {}) {
  const succ = new Map();
  for (const e of data.edges) { if (!succ.has(e.from)) succ.set(e.from, []); succ.get(e.from).push(e); }
  const rows = data.states.slice(0, maxRows).map((s) => {
    const out = (succ.get(s.id) || []).map((e) => `${e.action} → ${e.to === s.id ? 'self' : e.to}`).join('; ');
    const marks = Object.entries(data.bad || {}).filter(([, ids]) => ids.includes(s.id)).map(([n]) => n);
    const mark = (data.init.includes(s.id) ? '<span class="tag-init">initial</span> ' : '') +
      (marks.length ? `<span class="tag-bad">✗ bad: ${escapeHtml(marks.join(', '))}</span> ` : '');
    return `<tr><th scope="row">${mark}${s.id}</th>${data.vars.map((v) => `<td><code>${escapeHtml(short(fmt(s.v[v]), 80))}</code></td>`).join('')}<td>${escapeHtml(out)}</td></tr>`;
  }).join('');
  return `<div class="table-wrap"><table class="state-table"><caption>States and their successors</caption><thead><tr><th scope="col">State</th>` +
    data.vars.map((v) => `<th scope="col"><code>${escapeHtml(v)}</code></th>`).join('') + `<th scope="col">Steps (action → state)</th></tr></thead><tbody>${rows}</tbody></table></div>`;
}

/** "NeverFive violated", "no violation found", "deadlock reached": TLC's verdict in words. */
export function verdictWords(v) {
  if (!v) return '';
  if (v.kind === 'pass' || (v.holds && !v.name)) return 'TLC found no violation';
  if (v.kind === 'deadlock') return 'deadlock reached';
  return `${v.name || v.kind} ${v.holds ? 'holds' : 'violated'}`;
}

/** The static, no-JS rendering of a lab model. */
export function renderStatic(data, { uid = 'x' } = {}) {
  const n = data.states.length;
  const title = n <= 40
    ? `State graph of ${data.key}: one row per BFS level${data.trace ? ', trace states marked with a dot' : ''}`
    : `Number of states at each BFS level of ${data.key}`;
  const svg = n <= 40 ? svgGraph(data, title, uid) : svgHistogram(data, title);
  let verdict = '';
  if (data.verdict) {
    verdict = `<p class="verdict ${data.verdict.holds ? 'holds' : 'violated'}"><span class="g" aria-hidden="true">${data.verdict.holds ? '✓' : '✗'}</span>` +
      `${escapeHtml(verdictWords(data.verdict))}${data.loopTo !== undefined ? ' · loop' : ''}</p>`;
  }
  if (data.bad) {
    for (const [name, ids] of Object.entries(data.bad)) {
      verdict += `<p class="lab-note">TLC evaluated ${escapeHtml(name)} in every state: it holds in ${ids.length ? `state${ids.length > 1 ? 's' : ''} ${ids.join(', ')}` : 'none of them'}, marked ✗.</p>`;
    }
  }
  return { svg, verdict, trace: renderTraceList(data), table: renderTable(data) };
}

/* ------------------------------------------------------------------ */
/* Enrichment from the repository (scheduler, plausible-lie)           */
/* ------------------------------------------------------------------ */
//
// Some labs need more than TLC's graph. enrich() adds, from files in the
// repository and only when they exist:
//   any lab        `label`, `fairness`  from the variant's entry in labs/variants.json
//                                       ({"id": "wf", "cfg": "...", "label": "...",
//                                       "fairness": {"Acquire": "WF", "Next": "WF"}})
//   plausible-lie  `source`   the module TLC checked: { file, lines }
//                  `item`     the AI item's README front matter (id, kind, verdict,
//                             tags, revealed_by, provenance), plus `lines` and
//                             `answer` from its snippets.json entry for this module
//                  `message`  output/MESSAGE.md, the canned claim, as lines
//                  `output`   ./tla's report for the cfg (generated/out), as lines
//                  `taxonomy` the fixed AI tags (site/course.json ai_tags)
// Fixture text is data: the lab renders it with textContent only.

const readText = async (p) => { const { readFileSync, existsSync } = await import('node:fs'); return existsSync(p) ? readFileSync(p, 'utf8') : null; };
const lines = (t) => t.replace(/\r\n?/g, '\n').replace(/\n+$/, '').split('\n');

/** The cfg a fact key names, relative to the repository root. */
export function cfgOfKey(key) {
  if (key.startsWith('solutions/')) return `solutions/chapters/${key.slice('solutions/'.length)}.cfg`;
  if (/^(checkpoints|capstones|drills)\//.test(key)) return `${key}.cfg`;
  return `chapters/${key}.cfg`;
}

/** Minimal front matter: `key: value` and `key: [a, b]` lines between --- fences. */
export function frontMatter(text) {
  const m = /^---\n([\s\S]*?)\n---/.exec((text || '').replace(/\r\n?/g, '\n'));
  if (!m) return {};
  const out = {};
  for (const line of m[1].split('\n')) {
    const kv = /^([A-Za-z_][\w-]*):\s*(.*)$/.exec(line);
    if (!kv) continue;
    const v = kv[2].trim();
    out[kv[1]] = /^\[.*\]$/.test(v) ? v.slice(1, -1).split(',').map((x) => x.trim()).filter(Boolean) : v;
  }
  return out;
}

const ITEM_KEYS = ['id', 'kind', 'verdict', 'tags', 'revealed_by', 'provenance'];

export async function enrich(data, root) {
  const { join, dirname, basename } = await import('node:path');
  const vtext = await readText(join(root, 'labs', 'variants.json'));
  if (vtext) {
    const doc = JSON.parse(vtext);
    const list = (doc.variants || doc)[data.key];
    const v = Array.isArray(list) ? list.find((x) => x.id === (data.variant || 'base')) : null;
    if (v && typeof v.label === 'string') data.label = v.label;
    if (v && v.fairness && typeof v.fairness === 'object') data.fairness = v.fairness;
  }
  if (data.lab !== 'plausible-lie') return data;
  const cfg = cfgOfKey(data.key);
  const dir = dirname(cfg);
  const mod = `${dir}/${basename(cfg).split('.')[0]}.tla`;
  const src = await readText(join(root, mod));
  if (src !== null) data.source = { file: mod, lines: lines(src) };
  const aiDir = /\/ai\/[^/]+\/output$/.test(dir) ? dirname(dir) : null;
  if (aiDir) {
    const fm = frontMatter(await readText(join(root, aiDir, 'README.md')));
    const item = {};
    for (const k of ITEM_KEYS) if (fm[k] !== undefined) item[k] = fm[k];
    const sn = await readText(join(root, aiDir, 'snippets.json'));
    const entry = sn ? (JSON.parse(sn).snippets || []).find((s) => s.fact_key === data.key) : null;
    if (entry) {
      Object.assign(item, { verdict: entry.verdict, tags: [entry.tag], revealed_by: entry.revealed_by });
      if (Array.isArray(entry.lines)) item.lines = entry.lines;
      if (typeof entry.answer === 'string') item.answer = entry.answer;
    }
    if (Object.keys(item).length) data.item = item;
    const msg = await readText(join(root, dir, 'MESSAGE.md'));
    if (msg !== null) data.message = lines(msg);
  }
  const out = await readText(join(root, 'generated', 'out', `${data.key}.txt`));
  if (out !== null) data.output = lines(out);
  const course = await readText(join(root, 'site', 'course.json'));
  if (course) { const c = JSON.parse(course); if (Array.isArray(c.ai_tags)) data.taxonomy = c.ai_tags; }
  return data;
}

/**
 * A plausible-lie data file for an AI item with several snippets (one module
 * each), from its snippets.json: each snippet's source, ./tla report
 * (generated/out) and trace (generated/traces), with no state graph. Used for
 * items whose snippets stop at SANY or a TLC error, which have no graph.
 */
export async function snippetsData(aiDir, root, jar) {
  const { join } = await import('node:path');
  const sn = JSON.parse(await readText(join(root, aiDir, 'snippets.json')));
  const fm = frontMatter(await readText(join(root, aiDir, 'README.md')));
  const course = JSON.parse(await readText(join(root, 'site', 'course.json')) || '{}');
  const key = aiDir.replace(/^chapters\//, '');
  const snippets = [];
  for (const s of sn.snippets || []) {
    const srcText = await readText(join(root, aiDir, s.file));
    const out = await readText(join(root, 'generated', 'out', `${s.fact_key}.txt`));
    const tr = await readText(join(root, 'generated', 'traces', `${s.fact_key}.json`));
    const one = {
      n: s.n, module: s.module,
      source: srcText === null ? null : { file: `${aiDir}/${s.file}`, lines: lines(srcText) },
      item: { verdict: s.verdict, tags: [s.tag], revealed_by: s.revealed_by, lines: s.lines || [], ...(s.answer ? { answer: s.answer } : {}) },
      output: out === null ? null : lines(out),
    };
    if (tr) {
      const t = JSON.parse(tr);
      one.verdict = t.verdict;
      one.steps = (t.states || []).map((st) => ({ action: st.action, v: st.v }));
      one.vars = t.vars;
      if (t.loopTo) one.loopTo = t.loopTo;
    }
    snippets.push(one);
  }
  const item = {};
  for (const k of ITEM_KEYS) if (fm[k] !== undefined) item[k] = fm[k];
  return { lab: 'plausible-lie', key, variant: 'base', jar, vars: [], init: [], states: [], edges: [], item, snippets, taxonomy: course.ai_tags || [] };
}

/* ------------------------------------------------------------------ */
/* State-graph builder models against TLC (§7.11 Tier B, state-graph)  */
/* ------------------------------------------------------------------ */
//
// A builder model (labs/models/state-graph/<Id>.json, schema state-graph-model/1)
// names its TLA+ twin by fact key in `twin`. crossCheckBuilder() explores the
// model with the same core the browser runs (assets/labs/state-graph-core.js)
// and compares it with TLC's dump of the twin (convert() output): the same
// reachable states, the same initial state, and the same labelled steps.

/** Compare a builder model with TLC's graph of its twin. Returns { ok, problems, builder }. */
export async function crossCheckBuilder(model, tlcData) {
  const core = sgCore;
  const { compiled, data } = core.run(model);
  if (!compiled.ok) return { ok: false, problems: compiled.errors.map((e) => `${e.path}: ${e.msg}`), builder: null };
  const problems = [];
  if (compiled.blanks.length) problems.push(`blank updates (${compiled.blanks.map((b) => `${b.action}.${b.var}`).join(', ')}): a course model must say what every variable becomes`);
  if (data.error) problems.push(`the builder stops with an error: ${data.error.msg}`);
  if (data.truncated) problems.push('the builder hit its state cap');
  if (data.outside.length) problems.push(`the builder leaves a domain: ${data.outside.map((o) => `${o.var} = ${JSON.stringify(o.value)}`).join(', ')}`);
  const same = core.sameGraph(data, tlcData);
  problems.push(...same.problems.map((p) => p.replace('only in the first', 'only in the builder').replace('only in the second', 'only in TLC')));
  return { ok: problems.length === 0, problems, builder: data };
}

/**
 * The no-JS view of a builder model (§9.6): the graph the builder computes,
 * rendered like Tier A data. For build.mjs's Tier B branch of renderLab.
 */
export function renderModelStatic(model, { uid = 'x' } = {}) {
  const { compiled, data } = sgCore.run(model);
  if (!compiled.ok || !data) return { svg: '', verdict: '', trace: '', table: '' };
  return renderStatic({ lab: 'state-graph', key: model.title || model.id, variant: 'base', ...data }, { uid });
}

/** The cfg a builder model's twin names, relative to the repository root. */
export const twinCfg = (model) => (model && typeof model.twin === 'string' ? cfgOfKey(model.twin) : null);

/* ------------------------------------------------------------------ */
/* CLI                                                                 */
/* ------------------------------------------------------------------ */

async function main(argv) {
  const { readFileSync, writeFileSync, mkdirSync } = await import('node:fs');
  const { dirname } = await import('node:path');
  const a = {};
  for (let k = 0; k < argv.length; k++) if (argv[k].startsWith('--')) a[argv[k].slice(2)] = argv[k + 1]?.startsWith('--') ? true : argv[++k];
  const { fileURLToPath } = await import('node:url');
  const ROOT = dirname(dirname(dirname(fileURLToPath(import.meta.url))));
  if (a.snippets) {
    // node site/lib/labgen.mjs --snippets chapters/NN-slug/ai/K-slug --jar fdffef24 --out <file>
    if (!a.out || !a.jar) { console.error('labgen: --snippets needs --jar and --out'); process.exit(2); }
    const sd = await snippetsData(String(a.snippets).replace(/\/+$/, ''), ROOT, a.jar);
    mkdirSync(dirname(a.out), { recursive: true });
    writeFileSync(a.out, JSON.stringify(sd) + '\n');
    console.log(`labgen: ${sd.key}: ${sd.snippets.length} snippets`);
    return;
  }
  if (a['check-builder']) {
    // node site/lib/labgen.mjs --check-builder labs/models/state-graph/DialLock.json --dot <TLC dump of its twin>
    if (!a.dot) { console.error('labgen: --check-builder needs --dot (TLC\'s -dump dot,actionlabels of the twin)'); process.exit(2); }
    const model = JSON.parse(readFileSync(a['check-builder'], 'utf8'));
    const r = await crossCheckBuilder(model, convert({ lab: 'state-graph', key: model.twin || '', jar: a.jar || '', dot: readFileSync(a.dot, 'utf8') }));
    if (!r.ok) { console.error(`labgen: builder model ${model.id} differs from TLC's ${model.twin}:\n  ${r.problems.slice(0, 20).join('\n  ')}`); process.exit(1); }
    console.log(`labgen: builder model ${model.id} matches TLC's ${model.twin}: ${r.builder.states.length} states, ${r.builder.edges.length} steps`);
    return;
  }
  for (const req of ['lab', 'key', 'jar', 'dot', 'out']) if (!a[req]) { console.error(`labgen: missing --${req}`); process.exit(2); }
  let verdict;
  if (a.verdict) {
    const [kind, name, holds] = String(a.verdict).split(':');
    verdict = { kind, name, holds: holds === 'true' };
  }
  const data = convert({
    lab: a.lab, key: a.key, variant: a.variant || 'base', jar: a.jar, verdict,
    dot: readFileSync(a.dot, 'utf8'),
    trace: a.trace ? JSON.parse(readFileSync(a.trace, 'utf8')) : null,
  });
  await enrich(data, ROOT);
  const { gz, problems } = checkBudget(data);
  if (problems.length) { console.error(`labgen: ${a.key}: ${problems.join('; ')}`); process.exit(1); }
  mkdirSync(dirname(a.out), { recursive: true });
  writeFileSync(a.out, JSON.stringify(data) + '\n');
  console.log(`labgen: ${a.key} (${a.variant || 'base'}): ${data.states.length} states, ${data.edges.length} edges, ${(gz / 1024).toFixed(1)} KB gzipped`);
}

if (import.meta.url === `file://${process.argv[1]}`) main(process.argv.slice(2));
