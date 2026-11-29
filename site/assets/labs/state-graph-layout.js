// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Graph helpers shared by the state-graph and state-space labs, labgen and the
// tests: levels (BFS depth), layout (layered, fewer crossings) and sameGraph
// (equal reachable states and labelled steps, ids ignored). No DOM.
/* ------------------------------------------------------------------ */
/* Comparing two graphs (the TLC cross-check)                          */
/* ------------------------------------------------------------------ */

function canon(v) {
  if (v === null || typeof v !== 'object') return JSON.stringify(v);
  if (Array.isArray(v)) return `[${v.map(canon).join(',')}]`;
  const keys = Object.keys(v).sort();
  if (keys.length === 1 && (keys[0] === 'set')) return `{set:[${v.set.map(canon).sort().join(',')}]}`;
  return `{${keys.map((k) => `${JSON.stringify(k)}:${canon(v[k])}`).join(',')}}`;
}
const stateKey = (s, vars) => vars.map((n) => `${n}=${canon(s.v[n])}`).join(';');

/**
 * Do two Tier A shaped graphs reach the same states, with the same labelled
 * steps between them? State ids are ignored; variables are matched by name.
 */
export function sameGraph(a, b, { edges = true } = {}) {
  const problems = [];
  const va = [...a.vars].sort(), vb = [...b.vars].sort();
  if (va.join() !== vb.join()) return { ok: false, problems: [`variables differ: ${va.join(', ')} versus ${vb.join(', ')}`] };
  const ka = new Map(a.states.map((s) => [s.id, stateKey(s, va)]));
  const kb = new Map(b.states.map((s) => [s.id, stateKey(s, va)]));
  const sa = new Set(ka.values()), sb = new Set(kb.values());
  for (const k of sa) if (!sb.has(k)) problems.push(`only in the first: ${k}`);
  for (const k of sb) if (!sa.has(k)) problems.push(`only in the second: ${k}`);
  const ia = new Set(a.init.map((id) => ka.get(id))), ib = new Set(b.init.map((id) => kb.get(id)));
  for (const k of ia) if (!ib.has(k)) problems.push(`initial only in the first: ${k}`);
  for (const k of ib) if (!ia.has(k)) problems.push(`initial only in the second: ${k}`);
  if (edges) {
    const ea = new Set(a.edges.map((e) => `${ka.get(e.from)} -${e.action}-> ${ka.get(e.to)}`));
    const eb = new Set(b.edges.map((e) => `${kb.get(e.from)} -${e.action}-> ${kb.get(e.to)}`));
    for (const k of ea) if (!eb.has(k)) problems.push(`step only in the first: ${k}`);
    for (const k of eb) if (!ea.has(k)) problems.push(`step only in the second: ${k}`);
  }
  return { ok: problems.length === 0, problems };
}

/* ------------------------------------------------------------------ */
/* Layered layout                                                      */
/* ------------------------------------------------------------------ */

/** BFS depth from every initial state; rows in discovery order. */
export function levels(data) {
  const depth = new Map();
  const adj = new Map();
  for (const e of data.edges) { if (!adj.has(e.from)) adj.set(e.from, []); adj.get(e.from).push(e.to); }
  const q = [];
  for (const id of data.init) if (!depth.has(id)) { depth.set(id, 0); q.push(id); }
  for (let h = 0; h < q.length; h++) for (const t of adj.get(q[h]) || []) if (!depth.has(t)) { depth.set(t, depth.get(q[h]) + 1); q.push(t); }
  const rest = data.states.filter((s) => !depth.has(s.id)).map((s) => s.id); // not reachable from an initial state
  for (const id of rest) { depth.set(id, 0); q.push(id); }
  const rows = [];
  for (const id of q) (rows[depth.get(id)] ||= []).push(id);
  return { depth, rows, order: q };
}

function crossings(rows, edgesByRow) {
  let n = 0;
  for (let r = 0; r + 1 < rows.length; r++) {
    const col = new Map();
    rows[r].forEach((id, k) => col.set(id, k));
    rows[r + 1].forEach((id, k) => col.set(id, k));
    const es = edgesByRow[r] || [];
    for (let i = 0; i < es.length; i++) for (let j = i + 1; j < es.length; j++) {
      const [a1, b1] = es[i], [a2, b2] = es[j];
      if ((col.get(a1) - col.get(a2)) * (col.get(b1) - col.get(b2)) < 0) n++;
    }
  }
  return n;
}

/**
 * Rows by BFS depth, each row ordered to reduce crossings (barycentre sweeps),
 * and pixel positions for boxes of size w x h.
 */
export function layout(data, { w = 96, h = 34, gx = 26, gy = 54, pad = 24 } = {}) {
  const { depth, rows } = levels(data);
  const down = [], up = [];
  const edgesByRow = [];
  const pairSeen = new Set();
  for (const e of data.edges) {
    if (e.from === e.to) continue;
    const df = depth.get(e.from), dt = depth.get(e.to);
    if (dt === df + 1) {
      const k = `${e.from}>${e.to}`;
      if (pairSeen.has(k)) continue;
      pairSeen.add(k);
      (edgesByRow[df] ||= []).push([e.from, e.to]);
      (down[e.to] ||= []).push(e.from);
      (up[e.from] ||= []).push(e.to);
    }
  }
  let best = rows.map((r) => r.slice());
  let bestX = rows.length < 2 || data.edges.length > 4000 ? 0 : crossings(best, edgesByRow);
  let cur = rows.map((r) => r.slice());
  const pos = () => { const m = new Map(); cur.forEach((r) => r.forEach((id, k) => m.set(id, k / Math.max(1, r.length - 1 || 1)))); return m; };
  for (let it = 0; it < 6 && bestX > 0; it++) {
    const goingDown = it % 2 === 0;
    const range = goingDown ? cur.map((_, r) => r).slice(1) : cur.map((_, r) => r).reverse().slice(1);
    for (const r of range) {
      const p = pos();
      const nb = goingDown ? down : up;
      const key = new Map(cur[r].map((id, k) => {
        const ns = (nb[id] || []).filter((x) => p.has(x));
        return [id, ns.length ? ns.reduce((s, x) => s + p.get(x), 0) / ns.length : k / Math.max(1, cur[r].length - 1 || 1)];
      }));
      cur[r] = cur[r].map((id, k) => [id, key.get(id), k]).sort((x, y) => x[1] - y[1] || x[2] - y[2]).map((x) => x[0]);
    }
    const x = crossings(cur, edgesByRow);
    if (x < bestX) { bestX = x; best = cur.map((r) => r.slice()); }
  }
  const widest = Math.max(1, ...best.map((r) => r.length));
  const width = pad * 2 + widest * w + (widest - 1) * gx;
  const height = pad * 2 + best.length * h + Math.max(0, best.length - 1) * gy;
  const at = new Map();
  best.forEach((ids, r) => {
    const rowW = ids.length * w + (ids.length - 1) * gx;
    const x0 = (width - rowW) / 2;
    ids.forEach((id, k) => at.set(id, { x: x0 + k * (w + gx), y: pad + r * (h + gy), row: r, col: k }));
  });
  return { rows: best, pos: at, depth, width, height, w, h, crossings: bestX };
}
