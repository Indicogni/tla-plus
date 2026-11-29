// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// State Graph Explorer (AUTHORING.md §7.11, §9.3, §9.4). Three uses, one view:
//  - viewer:   TLC's reachable graph (Tier A data), one BFS depth per row;
//  - variants: the same, switching between TLC runs of one spec (data-variants);
//  - builder:  a guarded-command table (labs/models/state-graph/*.json, Tier B),
//              explored exactly in a Web Worker by state-graph-core.js.
// Click or focus a state for its variables, its steps out and the path to it.
// Above 300 states the drawing gives way to a table and a map. Below 760px the
// lab opens on its list view. The browser never evaluates a property: verdicts
// and traces come from TLC, and the builder says when a model is not checked.
//
// Keyboard on the graph: Left/Right move along a row, Down takes the first step
// out, 1-9 take that step, Up goes back along your walk, Enter shows the path
// from the start, Home goes to the start, "/" focuses Find.

import { layout, levels } from './state-graph-layout.js';

const BIG = 300;          // above this many states: table and map, no drawing
const MAP_MAX = 6000;     // above this, no map either
const PAGE = 100;         // table rows per "show more"
const LABEL_ALL = 28;     // draw every action label up to this many arrows
const NS = 'http://www.w3.org/2000/svg';

export const put = (el, ...kids) => el.replaceChildren(...kids.flat().filter((k) => k !== null && k !== undefined && k !== false && k !== ''));

function svg(tag, attrs = {}, ...kids) {
  const el = document.createElementNS(NS, tag);
  for (const [k, v] of Object.entries(attrs)) if (v !== null && v !== undefined && v !== false) el.setAttribute(k, String(v));
  for (const c of kids.flat()) if (c) el.append(c instanceof Node ? c : document.createTextNode(String(c)));
  return el;
}

function verdictWords(v) {
  if (!v) return '';
  if (v.kind === 'pass' || (v.holds && !v.name)) return 'TLC found no violation';
  if (v.kind === 'deadlock') return 'TLC reached a deadlock';
  return `${v.name || v.kind} ${v.holds ? 'holds' : 'violated'}`;
}

const human = (d) => String(d.label || d.variant || 'base');

function loadCss(href) {
  if (document.querySelector(`link[data-lab-css="${href}"]`)) return Promise.resolve();
  return new Promise((done) => {
    const l = document.createElement('link');
    l.rel = 'stylesheet';
    l.href = href;
    l.dataset.labCss = href;
    l.addEventListener('load', done);
    l.addEventListener('error', done);
    document.head.append(l);
    setTimeout(done, 2500);
  });
}

export async function mount(fig, data, api) {
  const builder = !!data && data.schema === 'state-graph-model/1';
  try {
    const [, mod] = await Promise.all([loadCss(`${api.BASE}assets/labs/state-graph.css`), builder ? import('./state-graph-builder.js') : null]);
    start(fig, data, api, mod);
  } catch {
    api.announce(fig, 'The interactive view could not start. The static view is still here.');
  }
}

function start(fig, data, api, mod) {
  const builder = !!mod;
  // The build's text view describes only the first file; this module has its own list view.
  for (const el of fig.querySelectorAll('.lab-text, .lab-trace')) el.hidden = true;
  const ex = explorer(fig, api, { builder });
  const live = api.h('div', { class: `lab-live sg${builder ? ' sg-builds' : ''}` });
  if (builder) {
    const b = mod.builderUi(fig, api, data, ex);
    live.append(b.el, ex.el);
    fig.querySelector('.lab-static').replaceWith(live);
    b.start();
    return;
  }
  const head = api.h('div', { class: 'sg-head' });
  live.append(head, ex.el);
  fig.querySelector('.lab-static').replaceWith(live);
  const srcs = (fig.dataset.variants || '').split(/\s+/).filter((s) => s.startsWith(api.BASE));
  const runs = [data];
  const verdict = api.h('p', { class: 'verdict', hidden: true });
  const about = api.h('p', { class: 'sg-about' });
  head.append(verdict, about);
  const showRun = (d, speak) => {
    verdict.hidden = !d.verdict;
    if (d.verdict) {
      verdict.className = `verdict ${d.verdict.holds ? 'holds' : 'violated'}`;
      put(verdict, api.h('span', { class: 'g', 'aria-hidden': 'true', text: d.verdict.holds ? '✓' : '✗' }), verdictWords(d.verdict));
    }
    about.textContent = `${srcs.length > 1 ? `Variant ${human(d)}. ` : ''}TLC reached ${d.states.length} distinct ${d.states.length === 1 ? 'state' : 'states'}` +
      ` and ${d.edges.length} ${d.edges.length === 1 ? 'step' : 'steps'}${d.trace ? `; its trace of ${d.trace.length} states is drawn in the accent colour` : ''}.`;
    ex.setData(d, { speak, label: srcs.length > 1 ? `Variant ${human(d)}` : '' });
  };
  if (srcs.length > 1) {
    const seg = api.h('div', { class: 'seg sg-var', role: 'group', 'aria-label': 'Variant: one TLC run each' });
    const buttons = srcs.map((src, k) => {
      const b = api.h('button', { type: 'button', 'aria-pressed': k === 0 ? 'true' : 'false', text: k === 0 ? human(data) : `variant ${k + 1}` });
      b.addEventListener('click', async () => {
        try {
          const d = runs[k] || (runs[k] = await fetchJson(src, api));
          buttons.forEach((x, j) => x.setAttribute('aria-pressed', j === k ? 'true' : 'false'));
          showRun(d, true);
        } catch { api.announce(fig, 'That variant could not load.'); }
      });
      return b;
    });
    seg.append(...buttons);
    head.prepend(api.h('div', { class: 'sg-vrow' }, api.h('span', { class: 'lbl', text: 'Variant' }), seg));
    srcs.slice(1).forEach(async (src, j) => {
      try { const d = runs[j + 1] = await fetchJson(src, api); buttons[j + 1].textContent = human(d); } catch { /* the button retries */ }
    });
  }
  showRun(data, false);
  api.announce(fig, `${data.states.length} states. ${api.narrow() ? 'The list view is open.' : 'Arrow keys walk the graph; press / to find a state.'}`);
}

async function fetchJson(src, api) {
  if (!src.startsWith(api.BASE)) throw new Error('bad source');
  const r = await fetch(src, { credentials: 'same-origin' });
  if (!r.ok) throw new Error(String(r.status));
  return r.json();
}

/* ================================================================== */
/* The explorer: graph or list, details panel, walk, find             */
/* ================================================================== */

function explorer(fig, api, { builder }) {
  const { h, fmt, announce } = api;
  const uid = fig.id || 'sg';
  let D = null, byId = new Map(), out = new Map(), inn = new Map(), lay = null, lv = null;
  let sel = null, walk = [], pathSet = new Set(), traceSet = new Set(), traceEdges = new Set(), hits = [], hitAt = -1;
  let view = api.narrow() ? 'list' : 'graph';
  let allLabels = false, shown = PAGE, labelMode = 'values';
  const nodeEl = new Map(), edgeEls = [];

  /* ---------- controls ---------- */
  const find = h('input', { type: 'search', class: 'num-in sg-find', id: `${uid}-find`, placeholder: builder ? 'shackle = "open"' : 'x = 2', autocomplete: 'off', spellcheck: 'false' });
  const findL = h('label', { class: 'lbl', for: find.id, text: 'Find' });
  const viewSeg = h('div', { class: 'seg', role: 'group', 'aria-label': 'View' });
  const graphB = h('button', { type: 'button', text: 'Graph' });
  const listB = h('button', { type: 'button', text: 'List' });
  viewSeg.append(graphB, listB);
  const labelsB = h('button', { type: 'button', class: 'btn', 'aria-pressed': 'false', text: 'All action labels' });
  const count = h('p', { class: 'sg-count', 'aria-live': 'off' });
  const ctl = h('div', { class: 'lab-ctl sg-ctl' }, viewSeg, h('span', { class: 'sg-f' }, findL, find), labelsB);
  const legend = h('p', { class: 'sg-legend' });
  const stage = h('div', { class: 'sg-stage' });
  const scroller = h('div', { class: 'sg-scroll', role: 'group', 'aria-label': 'State graph. Arrow keys walk it: Left and Right along a row, Down takes the first step out, a number takes that step, Up goes back, Enter shows the path from the start.' });
  const listBox = h('div', { class: 'sg-list' });
  const mapBox = h('div', { class: 'sg-map', hidden: true });
  stage.append(scroller, mapBox, listBox);
  const panel = h('section', { class: 'sg-panel', 'aria-labelledby': `${uid}-ph` });
  const walkBox = h('div', { class: 'sg-walk', hidden: true });
  const el = h('div', { class: 'sg-ex' }, ctl, count, legend, stage, panel, walkBox);

  graphB.addEventListener('click', () => setView('graph', true));
  listB.addEventListener('click', () => setView('list', true));
  labelsB.addEventListener('click', () => { allLabels = !allLabels; labelsB.setAttribute('aria-pressed', String(allLabels)); paint(); });
  find.addEventListener('input', () => { search(find.value); });
  find.addEventListener('keydown', (e) => {
    if (e.key === 'Enter') { e.preventDefault(); if (hits.length) { hitAt = (hitAt + 1) % hits.length; select(hits[hitAt], { focus: view === 'graph', speak: true }); } }
    if (e.key === 'Escape') { find.value = ''; search(''); }
  });

  /* ---------- data ---------- */
  function setData(d, { speak = false, label = '', keepSel = true } = {}) {
    const oldKey = keepSel && sel !== null && byId.get(sel) ? keyOf(byId.get(sel)) : null;
    D = d;
    byId = new Map(d.states.map((s) => [s.id, s]));
    out = new Map(); inn = new Map();
    const seen = new Set();
    for (const e of d.edges) {
      const k = `${e.from}>${e.to}>${e.action}`;
      if (seen.has(k)) continue;
      seen.add(k);
      (out.get(e.from) || out.set(e.from, []).get(e.from)).push(e);
      (inn.get(e.to) || inn.set(e.to, []).get(e.to)).push(e);
    }
    traceSet = new Set(d.trace || []);
    traceEdges = new Set();
    (d.trace || []).forEach((id, k, t) => { if (k) traceEdges.add(`${t[k - 1]}>${id}`); });
    if (d.loopTo !== undefined && d.trace?.length) traceEdges.add(`${d.trace[d.trace.length - 1]}>${d.loopTo}`);
    const big = d.states.length > BIG;
    const s0 = byId.get(d.init[0]);
    if (s0 && d.vars.length) find.placeholder = `${d.vars[d.vars.length - 1]} = ${fmt(s0.v[d.vars[d.vars.length - 1]])}`;
    lv = levels(d);
    const labels = d.states.map((s) => nodeLabel(s));
    labelMode = Math.max(0, ...labels.map((l) => l.length)) <= 26 ? 'values' : 'ids';
    const w = labelMode === 'values' ? Math.max(58, Math.min(212, 7.6 * Math.max(...labels.map((l) => l.length)) + 26)) : 64;
    lay = big ? (d.states.length <= MAP_MAX ? layout(d, { w: 6, h: 6, gx: 3, gy: 10, pad: 6 }) : null) : layout(d, { w, h: 34, gx: 30, gy: d.edges.length <= LABEL_ALL ? 76 : 58, pad: 34 });
    let keep = null;
    if (oldKey) keep = d.states.find((s) => keyOf(s) === oldKey)?.id ?? null;
    sel = keep ?? d.init[0] ?? d.states[0]?.id ?? null;
    walk = sel !== null ? [{ id: sel, action: '' }] : [];
    pathSet = new Set();
    graphB.disabled = big;
    if (big && view === 'graph') view = 'list';
    shown = PAGE;
    count.textContent = `${label ? `${label}: ` : ''}${d.states.length} ${d.states.length === 1 ? 'state' : 'states'}, ${d.edges.length} ${d.edges.length === 1 ? 'step' : 'steps'}, ${d.init.length} start ${d.init.length === 1 ? 'state' : 'states'}` +
      (big ? `. Over ${BIG} states the drawing would be unreadable, so the lab shows a table${lay ? ' and a map' : ''}.` : '.');
    put(legend, 
      labelMode === 'values' ? h('span', {}, 'Box label: ', h('code', { text: d.vars.join(' · ') })) : h('span', { text: 'Box label: the state’s number. Select a box for its values.' }),
      h('span', {}, h('span', { class: 'sg-key sg-key-start', 'aria-hidden': 'true', text: '▼' }), ' start'),
      d.trace ? h('span', {}, h('span', { class: 'sg-key sg-key-trace', 'aria-hidden': 'true', text: '●' }), ' on TLC’s trace') : null,
      d.bad ? h('span', {}, h('span', { class: 'sg-key sg-key-bad', 'aria-hidden': 'true', text: '✗' }), ` marked by TLC (${Object.keys(d.bad).join(', ')})`) : null,
      d.outside?.length ? h('span', {}, h('span', { class: 'sg-key sg-key-bad', 'aria-hidden': 'true', text: '✗' }), ' a value outside its variable’s values') : null);
    render();
    if (find.value) search(find.value, false);
    if (speak) announce(fig, `${label ? `${label}. ` : ''}${d.states.length} states, ${d.edges.length} steps. ${describe(sel)}`);
  }

  const keyOf = (s) => D.vars.map((v) => fmt(s.v[v])).join('\u0001');
  const val = (v) => (typeof v === 'string' ? v : fmt(v));
  function nodeLabel(s) { return D.vars.map((v) => val(s.v[v])).join(' · '); }
  const marksOf = (id) => [
    ...Object.entries(D.bad || {}).filter(([, ids]) => Array.isArray(ids) && ids.includes(id)).map(([n]) => `marked by TLC: ${n}`),
    ...(D.outside || []).filter((o) => o.id === id).map((o) => `${o.var} = ${fmt(o.value)} is outside ${o.var}’s values`)];
  const stepsOut = (id) => (out.get(id) || []);
  const shortest = (id) => {
    // BFS parents give a shortest path from a start state.
    const prev = new Map(D.init.map((i) => [i, null]));
    const q = [...D.init];
    for (let k = 0; k < q.length && !prev.has(id); k++) for (const e of stepsOut(q[k])) if (!prev.has(e.to)) { prev.set(e.to, { from: q[k], action: e.action }); q.push(e.to); }
    if (!prev.has(id)) return null;
    const p = [];
    for (let x = id; x !== null && x !== undefined;) { const pr = prev.get(x); p.unshift({ id: x, action: pr ? pr.action : '' }); x = pr ? pr.from : null; }
    return p;
  };

  /* ---------- rendering ---------- */
  function render() {
    nodeEl.clear();
    edgeEls.length = 0;
    scroller.replaceChildren();
    mapBox.replaceChildren();
    if (D.states.length <= BIG) drawGraph(); else if (lay) drawMap();
    renderList();
    setView(view, false);
    renderPanel();
    paint();
  }

  function drawGraph() {
    const { w, h: H, height, pos } = lay;
    // Room on the right for arrows that climb back up, self-loops and their labels.
    let extra = 0;
    for (const e of D.edges) {
      const a = pos.get(e.from), b = pos.get(e.to);
      const r = e.from === e.to ? a.x + w + 40 : b.row < a.row ? Math.max(a.x, b.x) + w + 30 + 16 * (a.row - b.row) + 8 * e.action.length / 2 + 12 : 0;
      extra = Math.max(extra, r - lay.width);
    }
    const width = lay.width + Math.max(0, extra);
    const root = svg('svg', { class: 'sg-svg', width: Math.ceil(width), height: Math.ceil(height), viewBox: `0 0 ${Math.ceil(width)} ${Math.ceil(height)}`, role: 'presentation' });
    const defs = svg('defs', {},
      svg('marker', { id: `${uid}-ah`, viewBox: '0 0 10 10', refX: 9, refY: 5, markerWidth: 7, markerHeight: 7, orient: 'auto-start-reverse' }, svg('path', { class: 'sg-ah', d: 'M0,0 L10,5 L0,10 z' })),
      svg('marker', { id: `${uid}-ahon`, viewBox: '0 0 10 10', refX: 9, refY: 5, markerWidth: 7, markerHeight: 7, orient: 'auto-start-reverse' }, svg('path', { class: 'sg-ah on', d: 'M0,0 L10,5 L0,10 z' })));
    root.append(defs);
    const gE = svg('g', { class: 'sg-edges' }), gL = svg('g', { class: 'sg-labels' }), gN = svg('g', { class: 'sg-nodes' });
    // One arrow per ordered pair of states; its label lists every action.
    const pairs = new Map();
    for (const e of D.edges) {
      const k = `${e.from}>${e.to}`;
      if (!pairs.has(k)) pairs.set(k, { from: e.from, to: e.to, actions: [] });
      const p = pairs.get(k);
      if (!p.actions.includes(e.action)) p.actions.push(e.action);
    }
    const drawn = [...pairs.values()];
    // Boxes count as taken, so labels avoid them.
    const boxes = D.states.map((st) => { const q = pos.get(st.id); return { x: q.x + w / 2, y: q.y + H / 2, w: w - 6, h: H }; });
    for (const p of drawn) {
      const a = pos.get(p.from), b = pos.get(p.to);
      // Each arrow is a cubic (a line is a cubic too); its label goes at the
      // first point along it that does not cover another label or a box.
      let c;
      if (p.from === p.to) {
        const x = a.x + w, y = a.y + H / 2;
        c = [x - 6, a.y + 4, x + 26, a.y - 22, x + 30, y + 18, x, y + 6];
      } else if (b.row === a.row + 1) {
        const x1 = a.x + w / 2, y1 = a.y + H, x2 = b.x + w / 2, y2 = b.y - 1;
        c = [x1, y1, x1 + (x2 - x1) / 3, y1 + (y2 - y1) / 3, x1 + 2 * (x2 - x1) / 3, y1 + 2 * (y2 - y1) / 3, x2, y2];
      } else if (b.row === a.row) {
        const x1 = a.x + w / 2, x2 = b.x + w / 2, y = a.y, lift = 30 + Math.min(40, Math.abs(x2 - x1) / 6);
        c = [x1, y, x1, y - lift, x2, y - lift, x2, y - 1];
      } else if (b.row < a.row) {
        const dx = 30 + 16 * (a.row - b.row);
        const x1 = a.x + w, y1 = a.y + H / 2, x2 = b.x + w + 1, y2 = b.y + H / 2;
        c = [x1, y1, x1 + dx, y1, x2 + dx, y2, x2, y2];
      } else {
        const bow = (a.x <= b.x ? -1 : 1) * (36 + 10 * (b.row - a.row));
        const x1 = a.x + w / 2, y1 = a.y + H, x2 = b.x + w / 2, y2 = b.y - 1;
        c = [x1, y1, x1 + bow, y1 + 50, x2 + bow, y2 - 50, x2, y2];
      }
      const d = p.from !== p.to && b.row === a.row + 1 ? `M${c[0]},${c[1]} L${c[6]},${c[7]}` : `M${c[0]},${c[1]} C${c[2]},${c[3]} ${c[4]},${c[5]} ${c[6]},${c[7]}`;
      const text = p.actions.join(', ');
      const tw = text.length * 6.8 + 12;
      const at = (t) => { const u = 1 - t; return [u * u * u * c[0] + 3 * u * u * t * c[2] + 3 * u * t * t * c[4] + t * t * t * c[6], u * u * u * c[1] + 3 * u * u * t * c[3] + 3 * u * t * t * c[5] + t * t * t * c[7]]; };
      const free = (x, y) => !boxes.some((q) => Math.abs(q.x - x) * 2 < q.w + tw + 4 && Math.abs(q.y - y) * 2 < q.h + 19);
      let [lx, ly] = p.from === p.to ? [c[2], c[3] + 10] : at(0.5);
      if (p.from !== p.to) for (const t of [0.5, 0.38, 0.62, 0.27, 0.73, 0.17, 0.83]) { const [x, y] = at(t); if (free(x, y)) { lx = x; ly = y; break; } }
      boxes.push({ x: lx, y: ly, w: tw, h: 17 });
      const path = svg('path', { class: 'sg-e', d, 'marker-end': `url(#${uid}-ah)` });
      const lab = svg('g', { class: 'sg-el' }, svg('rect', { x: lx - tw / 2, y: ly - 9, width: tw, height: 17, rx: 4 }), svg('text', { x: lx, y: ly + 4 }, text));
      gE.append(path);
      gL.append(lab);
      edgeEls.push({ p, path, lab });
    }
    for (const id of D.init) {
      const a = pos.get(id);
      if (!a) continue;
      gE.append(svg('path', { class: 'sg-start', d: `M${a.x + w / 2},${a.y - 26} L${a.x + w / 2},${a.y - 2}`, 'marker-end': `url(#${uid}-ah)` }));
    }
    for (const s of D.states) {
      const a = pos.get(s.id);
      const bad = marksOf(s.id).length > 0;
      const txt = labelMode === 'values' ? nodeLabel(s) : `s${s.id}`;
      const g = svg('g', { class: 'sg-n', tabindex: '-1', role: 'button', 'data-id': s.id, 'aria-label': `${txt}. ${ariaOf(s.id)}` },
        svg('rect', { x: a.x, y: a.y, width: w, height: H, rx: bad ? 1 : 7 }),
        svg('text', { x: a.x + w / 2, y: a.y + H / 2 + 4 }, (bad ? '✗ ' : '') + txt));
      if (D.init.includes(s.id)) g.classList.add('init');
      if (bad) g.classList.add('bad');
      g.addEventListener('click', () => select(s.id, { focus: true, speak: true }));
      gN.append(g);
      nodeEl.set(s.id, g);
    }
    root.append(gE, gL, gN);
    root.addEventListener('keydown', onKey);
    scroller.append(root);
  }

  function drawMap() {
    const { w, width, height, pos } = lay;
    const root = svg('svg', { class: 'sg-svg sg-mapsvg', viewBox: `0 0 ${Math.ceil(width)} ${Math.ceil(height)}`, 'aria-hidden': 'true', preserveAspectRatio: 'xMidYMin meet' });
    for (const s of D.states) {
      const a = pos.get(s.id);
      const c = svg('rect', { class: `sg-dot${marksOf(s.id).length ? ' bad' : ''}`, x: a.x, y: a.y, width: w, height: w, rx: 1 });
      c.addEventListener('click', () => select(s.id, { speak: true }));
      root.append(c);
      nodeEl.set(s.id, c);
    }
    mapBox.append(h('p', { class: 'lbl', text: 'Map: one dot per state, one row per distance from the start' }), root);
  }

  function renderList() {
    const q = find.value.trim();
    const rows = (q ? hits : D.states.map((s) => s.id));
    const table = h('table', { class: 'state-table sg-table' },
      h('caption', { text: q ? `${rows.length} of ${D.states.length} states match “${q}”` : 'Every state, with the steps out of it' }),
      h('thead', {}, h('tr', {}, h('th', { scope: 'col', text: 'State' }), ...D.vars.map((v) => h('th', { scope: 'col' }, h('code', { text: v }))), h('th', { scope: 'col', text: 'Steps (action → state)' }))));
    const body = h('tbody');
    for (const id of rows.slice(0, shown)) {
      const s = byId.get(id);
      const b = h('button', { type: 'button', class: 'sg-row', 'data-id': id, 'aria-label': `State ${id}${D.init.includes(id) ? ', a start state' : ''}` }, `${marksOf(id).length ? '✗ ' : ''}${id}`);
      b.addEventListener('click', () => select(id, { speak: true, toPanel: true }));
      const tags = [D.init.includes(id) ? h('span', { class: 'tag-init', text: 'start ' }) : null];
      body.append(h('tr', { 'data-id': id }, h('th', { scope: 'row' }, ...tags, b),
        ...D.vars.map((v) => h('td', {}, h('code', { text: fmt(s.v[v]) }))),
        h('td', { text: stepsOut(id).map((e) => `${e.action} → ${e.to === id ? 'itself' : e.to}`).join('; ') || 'none' })));
    }
    table.append(body);
    const more = rows.length > shown ? h('button', { type: 'button', class: 'btn', text: `Show ${Math.min(PAGE, rows.length - shown)} more (${rows.length - shown} not shown)` }) : null;
    if (more) more.addEventListener('click', () => { shown += PAGE; renderList(); paint(); });
    put(listBox, h('div', { class: 'table-wrap' }, table), more ? h('p', {}, more) : null);
  }

  function setView(v, speak) {
    if (v === 'graph' && D.states.length > BIG) v = 'list';
    view = v;
    graphB.setAttribute('aria-pressed', String(v === 'graph'));
    listB.setAttribute('aria-pressed', String(v === 'list'));
    scroller.hidden = v !== 'graph';
    listBox.hidden = v !== 'list';
    mapBox.hidden = !(D.states.length > BIG && lay);
    labelsB.hidden = v !== 'graph' || edgeEls.length <= LABEL_ALL;
    if (speak) announce(fig, v === 'graph' ? 'Graph view. Arrow keys walk the graph.' : 'List view: a table of every state.');
    if (v === 'graph') reveal(sel);
  }

  function ariaOf(id) {
    const s = byId.get(id);
    const outs = stepsOut(id);
    return `State ${id}${D.init.includes(id) ? ', a start state' : ''}: ${D.vars.map((v) => `${v} = ${fmt(s.v[v])}`).join(', ')}. ${outs.length} ${outs.length === 1 ? 'step' : 'steps'} out.${marksOf(id).length ? ` ${marksOf(id).join('; ')}.` : ''}`;
  }
  function describe(id) {
    if (id === null || !byId.has(id)) return '';
    const outs = stepsOut(id);
    return `${ariaOf(id).replace(/ \d+ steps? out\./, '')} ${outs.length ? `Steps out: ${outs.map((e, k) => `${k + 1} ${e.action}${e.to === id ? ' to itself' : ` to state ${e.to}`}`).join(', ')}.` : 'No arrow leaves this state.'}`;
  }

  /* ---------- selection, panel, walk ---------- */
  function select(id, { focus = false, speak = false, toPanel = false, step = null } = {}) {
    if (!byId.has(id)) return;
    if (step) {
      if (walk.length && walk[walk.length - 1].id === step.from) walk.push({ id, action: step.action });
      else walk = [{ id: step.from, action: '' }, { id, action: step.action }];
    } else if (!walk.length || walk[walk.length - 1].id !== id) walk = [{ id, action: '' }];
    sel = id;
    pathSet = new Set();
    renderPanel();
    paint();
    if (view === 'graph') reveal(id, focus);
    if (toPanel) panel.querySelector('h3')?.focus();
    if (speak) announce(fig, describe(id));
  }

  function reveal(id, focus = false) {
    const g = nodeEl.get(id);
    if (!g || D.states.length > BIG) return;
    nodeEl.forEach((x) => x.setAttribute('tabindex', '-1'));
    g.setAttribute('tabindex', '0');
    const a = lay.pos.get(id);
    if (a) {
      const left = a.x - 40, right = a.x + lay.w + 80, top = a.y - 40, bottom = a.y + lay.h + 40;
      const sx = scroller.scrollLeft, sy = scroller.scrollTop, cw = scroller.clientWidth, chh = scroller.clientHeight;
      const behavior = api.reduced() ? 'auto' : 'smooth';
      // Off screen: bring the box to the middle, not to the edge.
      let nx = sx, ny = sy;
      if (left < sx || right > sx + cw) nx = Math.max(0, a.x + lay.w / 2 - cw / 2);
      if (top < sy || bottom > sy + chh) ny = Math.max(0, a.y + lay.h / 2 - chh / 2);
      if (nx !== sx || ny !== sy) scroller.scrollTo({ left: nx, top: ny, behavior });
    }
    if (focus) g.focus({ preventScroll: true });
  }

  function renderPanel() {
    if (sel === null) { put(panel, ); return; }
    const s = byId.get(sel);
    const outs = stepsOut(sel);
    const marks = marksOf(sel);
    const hd = h('h3', { class: 'sg-ph', id: `${uid}-ph`, tabindex: '-1' }, `State ${sel}`,
      D.init.includes(sel) ? h('span', { class: 'tag-init', text: ' start' }) : null,
      traceSet.has(sel) ? h('span', { class: 'sg-tag', text: ' on TLC’s trace' }) : null);
    const vt = h('table', { class: 'sg-vt' }, h('caption', { class: 'vh', text: `Variables in state ${sel}` }),
      h('tbody', {}, D.vars.map((v) => h('tr', {}, h('th', { scope: 'row' }, h('code', { text: v })), h('td', {}, h('code', { text: fmt(s.v[v]) }))))));
    const list = h('ol', { class: 'sg-steps' });
    outs.forEach((e, k) => {
      const t = byId.get(e.to);
      const ch = D.vars.filter((v) => fmt(t.v[v]) !== fmt(s.v[v]));
      const b = h('button', { type: 'button', class: 'sg-step' },
        h('span', { class: 'sg-k', 'aria-hidden': 'true', text: k < 9 ? String(k + 1) : '' }),
        h('span', { class: 'sg-act', text: e.action }), ' ',
        h('span', { 'aria-hidden': 'true', text: '→ ' }), h('span', { class: 'vh', text: ' to ' }),
        e.to === sel ? 'this state' : `state ${e.to}`);
      b.addEventListener('click', () => select(e.to, { step: { from: sel, action: e.action }, speak: true, focus: false }));
      list.append(h('li', {}, b, h('span', { class: 'sg-diff', text: ch.length ? ch.map((v) => `${v} ${fmt(s.v[v])} → ${fmt(t.v[v])}`).join(', ') : 'nothing changes' })));
    });
    const pathB = h('button', { type: 'button', class: 'btn', text: 'Path from the start' });
    pathB.addEventListener('click', () => showPath());
    const backB = h('button', { type: 'button', class: 'btn', text: 'Back', disabled: walk.length < 2 });
    backB.addEventListener('click', back);
    put(panel, hd,
      marks.length ? h('p', { class: 'sg-mark' }, h('span', { 'aria-hidden': 'true', text: '✗ ' }), marks.join('; ')) : null,
      h('div', { class: 'sg-pcols' }, vt,
        h('div', {}, h('p', { class: 'lbl', text: outs.length ? 'Steps from here' : 'Steps from here: none' }),
          outs.length ? list : h('p', { class: 'muted small', text: 'No arrow leaves this state.' }),
          h('p', { class: 'tt-row' }, pathB, backB))));
    renderWalk();
  }

  function renderWalk() {
    walkBox.hidden = walk.length < 2 && !pathSet.size;
    if (walkBox.hidden) { put(walkBox, ); return; }
    const ol = h('ol', { class: 'sg-trail', 'aria-label': pathSet.size ? 'Path from the start' : 'Your walk' });
    walk.forEach((w, k) => {
      if (k) ol.append(h('li', { class: 'sg-tact' }, h('span', { 'aria-hidden': 'true', text: '→ ' }), w.action, h('span', { 'aria-hidden': 'true', text: ' →' })));
      const b = h('button', { type: 'button', class: 'sg-tstate', text: `${k === 0 && D.init.includes(w.id) ? 'start ' : ''}${w.id}` });
      b.addEventListener('click', () => { const keep = walk; select(w.id, { speak: true }); walk = keep; renderWalk(); paint(); });
      ol.append(h('li', {}, b));
    });
    const last = walk[walk.length - 1].id;
    const again = walk.slice(0, -1).findIndex((w) => w.id === last);
    const clear = h('button', { type: 'button', class: 'btn', text: 'Clear' });
    clear.addEventListener('click', () => { walk = [{ id: sel, action: '' }]; pathSet = new Set(); renderWalk(); paint(); announce(fig, 'Walk cleared.'); });
    put(walkBox, h('p', { class: 'lbl', text: pathSet.size ? 'Path from the start' : `Your walk: ${walk.length} states, ${walk.length - 1} ${walk.length === 2 ? 'step' : 'steps'}` }), ol,
      again >= 0 ? h('p', { class: 'small muted', text: `The walk is back at state ${last}, which it visited before: from here it can go round the same loop for ever.` }) : null,
      h('p', { class: 'tt-row' }, clear, D.trace ? traceButton() : null));
  }
  function traceButton() {
    const b = h('button', { type: 'button', class: 'btn', text: 'Walk TLC’s trace' });
    b.addEventListener('click', () => {
      walk = D.trace.map((id, k) => ({ id, action: k ? (stepsOut(D.trace[k - 1]).find((e) => e.to === id)?.action || '') : '' }));
      sel = D.trace[D.trace.length - 1];
      renderPanel(); paint(); reveal(sel);
      announce(fig, `TLC's trace: ${walk.map((w, k) => (k ? `${w.action} to state ${w.id}` : `start at state ${w.id}`)).join(', ')}.`);
    });
    return b;
  }

  function showPath() {
    const p = shortest(sel);
    if (!p) { announce(fig, 'No start state leads here.'); return; }
    walk = p;
    pathSet = new Set(p.map((x) => x.id));
    renderPanel(); paint();
    announce(fig, p.length === 1 ? `State ${sel} is a start state.` : `A shortest path from the start: ${p.map((x, k) => (k ? `${x.action} to state ${x.id}` : `state ${x.id}`)).join(', ')}. ${p.length} states, ${p.length - 1} ${p.length === 2 ? 'step' : 'steps'}.`);
  }
  function back() {
    if (walk.length < 2) return;
    walk.pop();
    const id = walk[walk.length - 1].id;
    const keep = walk;
    select(id, { focus: view === 'graph', speak: true });
    walk = keep;
    renderWalk(); paint();
  }

  /* ---------- painting (classes only) ---------- */
  function paint() {
    const walkIds = new Set(walk.map((w) => w.id));
    const walkEdges = new Set(walk.slice(1).map((w, k) => `${walk[k].id}>${w.id}`));
    const hitSet = new Set(hits);
    nodeEl.forEach((g, id) => {
      g.classList.toggle('sel', id === sel);
      g.classList.toggle('walk', walk.length > 1 && walkIds.has(id));
      g.classList.toggle('trace', traceSet.has(id));
      g.classList.toggle('hit', hitSet.has(id));
      if (g.tagName === 'g') g.setAttribute('aria-pressed', String(id === sel));
    });
    for (const { p, path, lab } of edgeEls) {
      const k = `${p.from}>${p.to}`;
      const on = walkEdges.has(k);
      const tr = traceEdges.has(k);
      const near = p.from === sel || p.to === sel;
      path.classList.toggle('on', on);
      path.classList.toggle('trace', tr && !on);
      path.classList.toggle('near', near && !on);
      path.setAttribute('marker-end', `url(#${uid}-${on || tr ? 'ahon' : 'ah'})`);
      lab.classList.toggle('show', allLabels || edgeEls.length <= LABEL_ALL || near || on);
      lab.classList.toggle('on', on || near);
    }
    for (const tr of listBox.querySelectorAll('tbody tr')) {
      const id = Number(tr.dataset.id);
      tr.classList.toggle('sel', id === sel);
      tr.classList.toggle('walk', walk.length > 1 && walkIds.has(id));
    }
  }

  /* ---------- find ---------- */
  function search(q, speak = true) {
    const t = q.trim().toLowerCase().replace(/\s+/g, ' ');
    hitAt = -1;
    if (!t) hits = [];
    else {
      const parts = t.split(/\s*,\s*/).filter(Boolean);
      hits = D.states.filter((s) => {
        const text = D.vars.map((v) => `${v} = ${fmt(s.v[v])}`).join('\n').toLowerCase() + `\nstate ${s.id}\ns${s.id}`;
        return parts.every((p) => text.includes(p) || text.includes(p.replace(/"/g, '')));
      }).map((s) => s.id);
    }
    shown = PAGE;
    renderList();
    paint();
    if (speak) announce(fig, t ? `${hits.length} of ${D.states.length} states match. ${hits.length ? 'Enter goes to the next one.' : ''}` : 'Find cleared.');
  }

  /* ---------- keyboard ---------- */
  function onKey(e) {
    if (e.altKey || e.ctrlKey || e.metaKey || sel === null) return;
    const a = lay.pos.get(sel);
    let go = null;
    if (e.key === 'ArrowLeft' || e.key === 'ArrowRight') {
      const row = lay.rows[a.row];
      go = row[a.col + (e.key === 'ArrowLeft' ? -1 : 1)] ?? null;
      if (go === null) { announce(fig, e.key === 'ArrowLeft' ? 'First state in this row.' : 'Last state in this row.'); e.preventDefault(); return; }
    } else if (e.key === 'ArrowDown' || /^[1-9]$/.test(e.key)) {
      const k = e.key === 'ArrowDown' ? stepsOut(sel).findIndex((x) => x.to !== sel) : Number(e.key) - 1;
      const st = stepsOut(sel)[k];
      e.preventDefault();
      if (!st) { announce(fig, stepsOut(sel).length ? `There is no step ${e.key}.` : 'No arrow leaves this state.'); return; }
      select(st.to, { step: { from: sel, action: st.action }, focus: true, speak: true });
      return;
    } else if (e.key === 'ArrowUp') {
      e.preventDefault();
      if (walk.length > 1) { back(); return; }
      const p = shortest(sel);
      if (p && p.length > 1) go = p[p.length - 2].id; else { announce(fig, 'This is a start state.'); return; }
    } else if (e.key === 'Home') go = D.init[0];
    else if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); showPath(); return; }
    else if (e.key === '/') { e.preventDefault(); find.focus(); return; }
    else return;
    e.preventDefault();
    if (go !== null && go !== undefined) select(go, { focus: true, speak: true });
  }
  fig.addEventListener('keydown', (e) => {
    if (e.key === '/' && !/^(INPUT|TEXTAREA|SELECT)$/.test(e.target.tagName) && !e.target.closest('.sg-scroll')) { e.preventDefault(); find.focus(); }
  });

  return { el, setData, get data() { return D; } };
}
