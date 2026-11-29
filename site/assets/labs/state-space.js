// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// State Space Lab (AUTHORING.md §7.11, §9.4). Four modes over TLC's own graphs:
//  - count:  every reachable state as a chip, by distance from the start or by
//            a variable's value; commit a count, then see TLC's;
//  - grow:   two or more variants of one model (data-variants, for example N = 2
//            and N = 3): states, steps and depth side by side, the last one
//            hidden until you predict it;
//  - fold:   two runs of one model, with and without SYMMETRY. The lab groups
//            the unreduced run's states by renaming model values, and shows the
//            groups only when every group lands on a state TLC kept;
//  - induct: a run whose initial states are all the candidate's states
//            (Init == TypeOK /\ Inv) and whose ALIAS marks, with lab_bad_<Inv>,
//            every state where Inv is false. Pick a state; see each one-step
//            successor and TLC's mark on it.
// The lab counts and groups TLC's states. It never evaluates Inv or Next.

import { levels } from './state-graph-layout.js';

const PAGE = 60;
const MAX_PERMS = 720;

/* ------------------------------------------------------------------ */
/* Pure helpers (tested in site/test/state-space.test.mjs)             */
/* ------------------------------------------------------------------ */

/** A canonical string for a §7.11 value: sets and function domains sorted. */
export function canon(v) {
  if (v === null || typeof v !== 'object') return JSON.stringify(v);
  if (v.mv !== undefined) return `@${v.mv}`;
  if (Array.isArray(v.set)) return `{${v.set.map(canon).sort().join(',')}}`;
  if (Array.isArray(v.seq)) return `<${v.seq.map(canon).join(',')}>`;
  if (Array.isArray(v.fn)) return `(${v.fn.map(([k, x]) => `${canon(k)}:${canon(x)}`).sort().join(',')})`;
  if (v.rec) return `[${Object.keys(v.rec).sort().map((k) => `${k}:${canon(v.rec[k])}`).join(',')}]`;
  return JSON.stringify(v);
}
export const stateCanon = (s, vars) => vars.map((n) => `${n}=${canon(s.v[n])}`).join(';');

/** A short reading of a value for chips and rows: no quotes, maps as "k: v". */
export function compact(v) {
  if (v === null || typeof v !== 'object') return typeof v === 'boolean' ? (v ? 'TRUE' : 'FALSE') : String(v);
  if (v.mv !== undefined) return v.mv;
  if (Array.isArray(v.set)) return `{${v.set.map(compact).join(', ')}}`;
  if (Array.isArray(v.seq)) return `<<${v.seq.map(compact).join(', ')}>>`;
  if (Array.isArray(v.fn)) return v.fn.map(([k, x]) => `${compact(k)}: ${compact(x)}`).join(', ');
  if (v.rec) return Object.entries(v.rec).map(([k, x]) => `${k}: ${compact(x)}`).join(', ');
  return JSON.stringify(v);
}

/** A whole state, briefly: "pc: [p1: idle, p2: idle] · turn: p1". */
export function compactState(vars, st) {
  const br = (v) => (v && typeof v === 'object' && (v.fn || v.rec) ? `[${compact(v)}]` : compact(v));
  return vars.length === 1 ? compact(st.v[vars[0]]) : vars.map((n) => `${n}: ${br(st.v[n])}`).join(' · ');
}

/** What changed from a to b, one level into records and functions: ["pc.p2 waiting → critical"]. */
export function changes(vars, a, b) {
  const out = [];
  for (const n of vars) {
    const x = a.v[n], y = b.v[n];
    if (canon(x) === canon(y)) continue;
    if (x && y && x.rec && y.rec) { for (const k of Object.keys(y.rec)) if (canon(x.rec[k]) !== canon(y.rec[k])) out.push(`${n}.${k} ${compact(x.rec[k])} → ${compact(y.rec[k])}`); continue; }
    if (x && y && x.fn && y.fn && x.fn.length === y.fn.length && x.fn.every(([k], i) => canon(k) === canon(y.fn[i][0]))) { x.fn.forEach(([k, v], i) => { if (canon(v) !== canon(y.fn[i][1])) out.push(`${n}[${compact(k)}] ${compact(v)} → ${compact(y.fn[i][1])}`); }); continue; }
    out.push(`${n} ${compact(x)} → ${compact(y)}`);
  }
  return out;
}

/** Replace model values by `map` (name -> name), everywhere in a value. */
export function rename(v, map) {
  if (v === null || typeof v !== 'object') return v;
  if (v.mv !== undefined) return map.has(v.mv) ? { mv: map.get(v.mv) } : v;
  if (Array.isArray(v.set)) return { set: v.set.map((x) => rename(x, map)) };
  if (Array.isArray(v.seq)) return { seq: v.seq.map((x) => rename(x, map)) };
  if (Array.isArray(v.fn)) return { fn: v.fn.map(([k, x]) => [rename(k, map), rename(x, map)]) };
  if (v.rec) return { rec: Object.fromEntries(Object.entries(v.rec).map(([k, x]) => [k, rename(x, map)])) };
  return v;
}

/** Model values in a run, grouped into families by their letters: w1, w2, w3 -> "w". */
export function families(data) {
  const all = new Set();
  const walk = (v) => {
    if (v === null || typeof v !== 'object') return;
    if (v.mv !== undefined) { all.add(v.mv); return; }
    for (const x of v.set || v.seq || []) walk(x);
    for (const [k, x] of v.fn || []) { walk(k); walk(x); }
    if (v.rec) for (const x of Object.values(v.rec)) walk(x);
  };
  for (const s of data.states) for (const n of data.vars) walk(s.v[n]);
  const fam = new Map();
  for (const m of all) { const k = m.replace(/\d+$/, ''); if (!fam.has(k)) fam.set(k, []); fam.get(k).push(m); }
  return [...fam.values()].filter((f) => f.length > 1).map((f) => f.sort((a, b) => a.localeCompare(b, 'en', { numeric: true })));
}

function* perms(list) {
  if (list.length <= 1) { yield list.slice(); return; }
  for (let i = 0; i < list.length; i++) for (const p of perms([...list.slice(0, i), ...list.slice(i + 1)])) yield [list[i], ...p];
}
const fact = (n) => (n <= 1 ? 1 : n * fact(n - 1));

/**
 * Can every state of `big` be renamed (within one family of model values, or
 * within all of them) onto a state of `small`, hitting every state of `small`?
 * Returns { family, groups: Map(smallId -> [bigIds]), via: Map(bigId -> renaming) } or null.
 */
export function fold(big, small) {
  const vars = [...big.vars].sort();
  if (vars.join() !== [...small.vars].sort().join() || big.states.length <= small.states.length) return null;
  const target = new Map(small.states.map((s) => [stateCanon(s, vars), s.id]));
  const fams = families(big);
  const tries = [...fams.map((f) => [f]), ...(fams.length > 1 ? [fams] : [])];
  for (const group of tries) {
    if (group.reduce((n, f) => n * fact(f.length), 1) > MAX_PERMS) continue;
    let maps = [new Map()];
    for (const f of group) {
      const next = [];
      for (const m of maps) for (const p of perms(f)) { const n = new Map(m); f.forEach((x, i) => n.set(x, p[i])); next.push(n); }
      maps = next;
    }
    const groups = new Map(), via = new Map();
    let ok = true;
    for (const s of big.states) {
      let hit = null;
      for (const m of maps) {
        const id = target.get(vars.map((n) => `${n}=${canon(rename(s.v[n], m))}`).join(';'));
        if (id !== undefined) { hit = { id, m }; break; }
      }
      if (!hit) { ok = false; break; }
      if (!groups.has(hit.id)) groups.set(hit.id, []);
      groups.get(hit.id).push(s.id);
      via.set(s.id, hit.m);
    }
    if (ok && groups.size === small.states.length) return { family: group.flat(), groups, via };
  }
  return null;
}

/** Induct mode: states where the mark is off (Inv holds) and some step leads to a marked state. */
export function ctis(data, mark) {
  const bad = new Set((data.bad && data.bad[mark]) || []);
  const out = new Map();
  for (const e of data.edges) {
    if (!bad.has(e.from) && bad.has(e.to)) { if (!out.has(e.from)) out.set(e.from, []); out.get(e.from).push(e); }
  }
  return out;
}

/** States per BFS level. */
export function perLevel(data) {
  const { rows } = levels(data);
  return rows.map((r) => r.length);
}

/* ------------------------------------------------------------------ */
/* View                                                                */
/* ------------------------------------------------------------------ */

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
  await loadCss(`${api.BASE}assets/labs/state-space.css`);
  const srcs = (fig.dataset.variants || '').split(/\s+/).filter((s) => s.startsWith(api.BASE));
  const runs = [data];
  for (const src of srcs.slice(1)) {
    try { const r = await fetch(src, { credentials: 'same-origin' }); if (r.ok) runs.push(await r.json()); } catch { /* shown as fewer runs */ }
  }
  try { build(fig, runs, api); } catch {
    api.announce(fig, 'The interactive view could not start. The static view and its table are still here.');
  }
}

const NS = 'http://www.w3.org/2000/svg';
function svg(tag, attrs = {}, ...kids) {
  const el = document.createElementNS(NS, tag);
  for (const [k, v] of Object.entries(attrs)) if (v !== null && v !== undefined) el.setAttribute(k, String(v));
  for (const c of kids.flat()) if (c) el.append(c instanceof Node ? c : document.createTextNode(String(c)));
  return el;
}

function build(fig, runs, api) {
  const { h, fmt, announce } = api;
  const put = (el, ...kids) => el.replaceChildren(...kids.flat().filter((k) => k !== null && k !== undefined && k !== false && k !== ''));
  const uid = fig.id || 'ss';
  const data = runs[0];
  const nameOf = (d) => d.label || d.variant || 'base';
  const short = (s, n = 46) => (s.length > n ? `${s.slice(0, n - 1)}…` : s);
  const text = (d, s) => d.vars.map((v) => `${v} = ${fmt(s.v[v])}`).join(', ');
  const plural = (n, one, many) => `${n} ${n === 1 ? one : many}`;

  // Which modes the data supports.
  let folded = null;
  if (runs.length === 2) {
    const [a, b] = runs[0].states.length >= runs[1].states.length ? runs : [runs[1], runs[0]];
    const f = fold(a, b);
    if (f) folded = { big: a, small: b, ...f };
  }
  const marks = Object.keys(data.bad || {});
  const modes = ['count'];
  if (runs.length > 1 && !folded) modes.push('grow');
  if (folded) modes.push('fold');
  if (marks.length) modes.push('induct');
  let mode = modes.includes(fig.dataset.mode) ? fig.dataset.mode : marks.length ? 'induct' : folded ? 'fold' : runs.length > 1 ? 'grow' : 'count';
  const LABEL = { count: 'Count', grow: 'Grow', fold: 'Fold', induct: 'Induct' };

  const seg = h('div', { class: 'seg', role: 'group', 'aria-label': 'Mode' });
  const segB = modes.map((m) => {
    const b = h('button', { type: 'button', text: LABEL[m] });
    b.addEventListener('click', () => { mode = m; render(); announce(fig, `${LABEL[m]} mode. ${intro.textContent}`); });
    seg.append(b);
    return [m, b];
  });
  const intro = h('p', { class: 'ss-intro' });
  const body = h('div', { class: 'ss-body' });
  const live = h('div', { class: 'lab-live ss' }, modes.length > 1 ? h('div', { class: 'lab-ctl' }, h('span', { class: 'lbl', text: 'Mode' }), seg) : null, intro, body);

  /* ---------- find (AUTHORING §9.6): "/" focuses it in count, fold and induct ---------- */
  // A state matches when every comma-separated part of the query appears in "name = value"
  // for its variables or in "state <id>". Each mode keeps its own query.
  const query = { count: '', fold: '', induct: '' };
  let findEl = null, findMsg = '';
  const norm = (t) => t.trim().toLowerCase().replace(/\s+/g, ' ');
  const matches = (q, hay) => {
    const parts = norm(q).split(/\s*,\s*/).filter(Boolean);
    const t = hay.toLowerCase();
    return parts.every((x) => t.includes(x) || t.includes(x.replace(/"/g, '')));
  };
  const hay = (d, s) => `${d.vars.map((v) => `${v} = ${fmt(s.v[v])}`).join('\n')}\nstate ${s.id}`;
  function finder(m, placeholder, rerender) {
    const id = `${uid}-q-${m}`;
    const q = h('input', { type: 'search', class: 'num-in ss-q', id, placeholder, autocomplete: 'off', spellcheck: 'false', 'aria-keyshortcuts': '/' });
    q.value = query[m];
    const redo = () => {
      rerender();
      const nq = document.getElementById(id);
      if (nq) { nq.focus(); nq.setSelectionRange(nq.value.length, nq.value.length); }
      announce(fig, query[m].trim() ? findMsg : 'Find cleared.');
    };
    q.addEventListener('input', () => { query[m] = q.value; redo(); });
    q.addEventListener('keydown', (e) => { if (e.key === 'Escape' && q.value) { e.preventDefault(); query[m] = ''; redo(); } });
    findEl = q;
    return h('span', { class: 'ss-qf' }, h('label', { class: 'lbl', for: id, text: 'Find' }), q);
  }
  api.slash(fig, () => (mode === 'grow' ? 'Grow mode has nothing to search: its table has one row per TLC run.' : findEl));

  function render() {
    findEl = null;
    segB.forEach(([m, b]) => b.setAttribute('aria-pressed', String(m === mode)));
    ({ count: renderCount, grow: renderGrow, fold: renderFold, induct: renderInduct })[mode]();
  }

  /* ---------- a guess, then TLC's number ---------- */
  function guess(label, truth, onReveal) {
    const id = `${uid}-guess-${mode}`;
    const input = h('input', { type: 'number', class: 'num-in', id, min: '0', step: '1', inputmode: 'numeric' });
    const check = h('button', { type: 'button', class: 'btn primary', text: 'Check' });
    const skip = h('button', { type: 'button', class: 'btn', text: 'Show TLC’s count' });
    const res = h('p', { class: 'ss-res', hidden: true });
    const done = (g) => {
      res.hidden = false;
      const n = Number(g);
      const diff = Number.isFinite(n) && g !== '' ? n - truth : null;
      put(res, h('span', { class: 'g', 'aria-hidden': 'true', text: diff === 0 ? '✓' : '●' }),
        `TLC: ${truth}.`, diff === null ? '' : diff === 0 ? ' Your count matches.' : ` Yours: ${n}, ${Math.abs(diff)} ${diff > 0 ? 'more' : 'fewer'}.`);
      res.className = `ss-res${diff === 0 ? ' right' : ''}`;
      check.disabled = true; skip.disabled = true; input.disabled = true;
      onReveal();
      announce(fig, `TLC: ${truth}.${diff === null ? '' : diff === 0 ? ' Your count matches.' : ` Yours: ${n}, ${Math.abs(diff)} ${diff > 0 ? 'more' : 'fewer'}.`}`);
    };
    check.addEventListener('click', () => { if (input.value.trim() === '') { announce(fig, 'Type a number first, or choose Show TLC’s count.'); input.focus(); return; } done(input.value.trim()); });
    input.addEventListener('keydown', (e) => { if (e.key === 'Enter') { e.preventDefault(); check.click(); } });
    skip.addEventListener('click', () => done(''));
    return h('div', { class: 'ss-guess' }, h('label', { for: id, class: 'lbl', text: label }), h('div', { class: 'lab-ctl' }, input, check, skip), res);
  }

  /* ---------- count ---------- */
  let countShown = false, countBy = 'level';
  const counted = new Set();
  function renderCount() {
    intro.textContent = `Every state TLC reached in ${data.key || 'this model'}, one chip each. Mark chips as you count them, then commit a number.`;
    const scalar = data.vars.filter((v) => new Set(data.states.map((s) => canon(s.v[v]))).size <= 12);
    const by = h('select', { class: 'btn ss-by', id: `${uid}-by` }, h('option', { value: 'level', text: 'distance from the start' }), scalar.map((v) => h('option', { value: v, text: `value of ${v}` })));
    by.value = countBy;
    by.addEventListener('change', () => { countBy = by.value; renderCount(); announce(fig, `Grouped by ${by.options[by.selectedIndex].text}.`); });
    const tally = h('p', { class: 'ss-tally', 'aria-live': 'polite' });
    const setTally = () => { tally.textContent = `You have marked ${plural(counted.size, 'chip', 'chips')}.`; };
    let groups;
    if (countBy === 'level') {
      const { rows } = levels(data);
      groups = rows.map((ids, k) => ({ title: k === 0 ? 'The start' : `${plural(k, 'step', 'steps')} from the start`, ids }));
    } else {
      const m = new Map();
      for (const s of data.states) { const k = fmt(s.v[countBy]); if (!m.has(k)) m.set(k, []); m.get(k).push(s.id); }
      groups = [...m].map(([k, ids]) => ({ title: `${countBy} = ${k}`, ids }));
    }
    const byId = new Map(data.states.map((s) => [s.id, s]));
    if (query.count.trim()) groups = groups.map((g) => ({ ...g, ids: g.ids.filter((id) => matches(query.count, hay(data, byId.get(id)))) })).filter((g) => g.ids.length);
    const nShown = groups.reduce((a, g) => a + g.ids.length, 0);
    // Before TLC's count is shown, Find does not give the total away.
    findMsg = countShown ? `${nShown} of ${data.states.length} states match.` : `${plural(nShown, 'state matches', 'states match')}.`;
    const findBox = finder('count', `${data.vars[0] || 'x'} = `, renderCount);
    const chips = [];
    const box = h('div', { class: 'ss-groups' }, nShown ? null : h('p', { class: 'small muted', text: 'No state matches Find.' }), groups.map((g) => h('section', { class: 'ss-group', 'aria-label': g.title },
      h('p', { class: 'ss-gh' }, h('span', { class: 'lbl', text: g.title }), countShown ? h('span', { class: 'ss-n', text: plural(g.ids.length, 'state', 'states') }) : null),
      h('ul', { class: 'ss-chips' }, g.ids.map((id) => {
        const s = byId.get(id);
        const full = text(data, s);
        const shown = compactState(data.vars, s);
        // The accessible name starts with the visible text (WCAG 2.5.3); the TLA+ form stays in the title.
        const b = h('button', { type: 'button', class: 'ss-chip', 'aria-pressed': String(counted.has(id)), title: full, 'aria-label': `${shown}. ${counted.has(id) ? 'Counted' : 'Not counted yet'}.` },
          h('span', { class: 'ss-tick', 'aria-hidden': 'true', text: counted.has(id) ? '✓' : '' }), shown);
        b.addEventListener('click', () => {
          if (counted.has(id)) counted.delete(id); else counted.add(id);
          b.setAttribute('aria-pressed', String(counted.has(id)));
          b.firstChild.textContent = counted.has(id) ? '✓' : '';
          b.setAttribute('aria-label', `${shown}. ${counted.has(id) ? 'Counted' : 'Not counted yet'}.`);
          setTally();
        });
        chips.push(b);
        return h('li', {}, b);
      })))));
    api.rove(chips);
    setTally();
    const clear = h('button', { type: 'button', class: 'btn', text: 'Clear marks' });
    clear.addEventListener('click', () => { counted.clear(); renderCount(); announce(fig, 'Marks cleared.'); });
    put(body,
      countShown ? h('p', { class: 'ss-total' }, h('strong', { text: `TLC reached ${plural(data.states.length, 'distinct state', 'distinct states')}` }), ` and ${plural(data.edges.length, 'step', 'steps')} between them, from ${plural(data.init.length, 'initial state', 'initial states')}.`)
        : guess('How many distinct states did TLC reach?', data.states.length, () => { countShown = true; renderCount(); }),
      h('div', { class: 'lab-ctl' }, h('label', { class: 'lbl', for: by.id, text: 'Group by' }), by, clear, findBox), tally, box);
  }

  /* ---------- grow ---------- */
  let growShown = false;
  function renderGrow() {
    intro.textContent = `The same model in ${runs.length} variants, each a TLC run. Predict the last one before you look.`;
    const famText = (d) => families(d).map((f) => f.join(', ')).join('; ');
    const max = Math.max(...runs.map((d) => d.states.length));
    const rows = runs.map((d, k) => {
      const hide = k === runs.length - 1 && !growShown;
      const lv = perLevel(d);
      const ratio = k ? d.states.length / runs[k - 1].states.length : null;
      const bar = h('span', { class: 'ss-bar' }, h('span', { class: `ss-fill w${Math.max(1, Math.round((d.states.length / max) * 20))}` }));
      return h('tr', {},
        h('th', { scope: 'row' }, h('span', { text: nameOf(d) }), famText(d) ? h('span', { class: 'ss-fam', text: famText(d) }) : null),
        h('td', {}, hide ? h('span', { class: 'ss-hide', text: '?' }) : [h('strong', { text: String(d.states.length) }), bar]),
        h('td', { text: hide ? '?' : String(d.edges.length) }),
        h('td', { text: hide ? '?' : String(lv.length) }),
        h('td', { text: hide || ratio === null ? '' : `× ${ratio.toFixed(1)}` }),
        h('td', {}, hide ? null : spark(lv, `States at each distance from the start in ${nameOf(d)}`)));
    });
    const table = h('div', { class: 'table-wrap' }, h('table', { class: 'state-table ss-grow' },
      h('caption', { text: 'One row per TLC run' }),
      h('thead', {}, h('tr', {}, ['Variant', 'Distinct states', 'Steps', 'Levels', 'Growth', 'States per level'].map((t) => h('th', { scope: 'col', text: t })))),
      h('tbody', {}, rows)));
    const last = runs[runs.length - 1];
    put(body, growShown ? null : guess(`Predict: how many distinct states for ${nameOf(last)}?`, last.states.length, () => { growShown = true; renderGrow(); }), table,
      h('p', { class: 'small muted', text: '“Levels” counts the rows of the breadth-first search: distances from the start, 0 included.' }));
  }
  function spark(counts, label) {
    const W = 6, G = 2, H = 28, max = Math.max(...counts);
    return svg('svg', { class: 'ss-spark', viewBox: `0 0 ${counts.length * (W + G)} ${H}`, width: counts.length * (W + G), height: H, role: 'img', 'aria-label': `${label}: ${counts.join(', ')}` },
      counts.map((c, k) => svg('rect', { x: k * (W + G), y: H - Math.max(1, Math.round((c / max) * H)), width: W, height: Math.max(1, Math.round((c / max) * H)) })));
  }

  /* ---------- fold ---------- */
  let openGroup = null;
  function renderFold() {
    const { big, small, groups, via, family } = folded;
    intro.textContent = `Two TLC runs of one model. Without symmetry: ${big.states.length} distinct states. With SYMMETRY: ${small.states.length}. The lab grouped the first run’s states by renaming ${family.join(', ')}, and each group lands on a state TLC kept.`;
    const sb = new Map(big.states.map((s) => [s.id, s]));
    const ss = new Map(small.states.map((s) => [s.id, s]));
    const all = [...groups].sort((a, b) => b[1].length - a[1].length || a[0] - b[0]);
    // A card matches on the state TLC kept or on any state it stands for.
    const list = query.fold.trim() ? all.filter(([rep, ids]) => matches(query.fold, [hay(small, ss.get(rep)), ...ids.map((id) => hay(big, sb.get(id)))].join('\n'))) : all;
    findMsg = `${list.length} of ${all.length} ${all.length === 1 ? 'card matches' : 'cards match'}.`;
    const findBox = finder('fold', `${small.vars[0] || 'x'} = `, renderFold);
    const cards = list.map(([rep, ids]) => {
      const b = h('button', { type: 'button', class: 'ss-fold', 'aria-expanded': String(openGroup === rep), 'aria-label': `${text(small, ss.get(rep))}. Stands for ${plural(ids.length, 'state', 'states')}.` },
        h('span', { class: 'ss-dots', 'aria-hidden': 'true' }, ids.map(() => h('span', { class: 'ss-dot' }))),
        h('span', { class: 'ss-fv', text: compactState(small.vars, ss.get(rep)) }),
        h('span', { class: 'ss-n', text: `× ${ids.length}` }));
      b.addEventListener('click', () => { openGroup = openGroup === rep ? null : rep; renderFold(); document.querySelector(`#${CSS.escape(uid)} .ss-fold[aria-expanded="true"]`)?.focus(); });
      const detail = openGroup === rep ? h('ol', { class: 'ss-members' }, ids.map((id) => {
        const m = via.get(id);
        const sw = [...m].filter(([a, c]) => a !== c).map(([a, c]) => `${a} → ${c}`);
        return h('li', {}, h('code', { text: short(text(big, sb.get(id)), 120) }), h('span', { class: 'ss-ren', text: sw.length ? `rename ${sw.join(', ')}` : 'TLC kept this one as it is' }));
      })) : null;
      return h('li', { class: 'ss-fi' }, b, detail);
    });
    api.rove(cards.map((c) => c.querySelector('button')));
    put(body,
      h('p', { class: 'ss-total' }, h('strong', { text: `${big.states.length} → ${small.states.length}` }), ` (${nameOf(big)} → ${nameOf(small)}). Each dot is a state of the run without symmetry; each card is one state TLC kept. Open a card to see the renaming.`),
      h('div', { class: 'lab-ctl' }, findBox),
      list.length ? null : h('p', { class: 'small muted', text: 'No card matches Find.' }),
      h('ul', { class: 'ss-folds' }, cards));
  }

  /* ---------- induct ---------- */
  let mark = marks[0], filter = 'all', pick = null, shown = PAGE;
  function renderInduct() {
    const bad = new Set((data.bad && data.bad[mark]) || []);
    const cti = ctis(data, mark);
    const byId = new Map(data.states.map((s) => [s.id, s]));
    const outs = new Map();
    for (const e of data.edges) { if (!outs.has(e.from)) outs.set(e.from, []); outs.get(e.from).push(e); }
    const init = new Set(data.init);
    intro.textContent = `TLC started from ${plural(data.init.length, 'initial state', 'initial states')} and reached ${plural(data.states.length, 'state', 'states')} in all. It marked ${plural(bad.size, 'state', 'states')} where ${mark} is false. Pick a state to see its steps.`;
    const verdictOf = (id) => (bad.has(id) ? h('span', { class: 'ss-v bad' }, h('span', { 'aria-hidden': 'true', text: '✗ ' }), `${mark} false`) : h('span', { class: 'ss-v ok' }, h('span', { 'aria-hidden': 'true', text: '✓ ' }), `${mark} true`));
    const F = { all: ['Every state', () => true], holds: [`${mark} true`, (id) => !bad.has(id)], fails: [`${mark} false`, (id) => bad.has(id)], cti: [`${mark} true, one step from false`, (id) => cti.has(id)] };
    const fseg = h('div', { class: 'seg ss-filter', role: 'group', 'aria-label': 'Show' }, Object.entries(F).map(([k, [t]]) => {
      const b = h('button', { type: 'button', 'aria-pressed': String(k === filter), text: t });
      b.addEventListener('click', () => { filter = k; shown = PAGE; renderInduct(); announce(fig, `${t}: ${data.states.filter((s) => F[k][1](s.id)).length} states.`); });
      return b;
    }));
    const ids = data.states.filter((s) => F[filter][1](s.id) && (!query.induct.trim() || matches(query.induct, hay(data, s)))).map((s) => s.id);
    findMsg = `${ids.length} of ${data.states.length} states match.`;
    const findBox = finder('induct', `${data.vars[0] || 'pc'} = `, () => { shown = PAGE; renderInduct(); });
    const rowBs = [];
    const rows = ids.slice(0, shown).map((id) => {
      const b = h('button', { type: 'button', class: 'ss-row', 'aria-pressed': String(id === pick), text: String(id), 'aria-label': `State ${id}` });
      rowBs.push(b);
      b.addEventListener('click', () => { pick = id; renderInduct(); document.getElementById(`${uid}-ph`)?.focus(); announce(fig, describe(id)); });
      return h('tr', { class: id === pick ? 'sel' : '' }, h('th', { scope: 'row' }, b),
        h('td', {}, h('code', { text: compactState(data.vars, byId.get(id)) })),
        h('td', {}, verdictOf(id)), h('td', { text: init.has(id) ? 'yes' : 'no' }), h('td', { text: String((outs.get(id) || []).length) }));
    });
    api.rove(rowBs);
    const more = ids.length > shown ? h('button', { type: 'button', class: 'btn', text: `Show ${Math.min(PAGE, ids.length - shown)} more (${ids.length - shown} not shown)` }) : null;
    if (more) more.addEventListener('click', () => { shown += PAGE; renderInduct(); });
    function describe(id) {
      const o = outs.get(id) || [];
      return `State ${id}: ${text(data, byId.get(id))}. ${bad.has(id) ? `${mark} is false here.` : `${mark} is true here.`} ${o.length ? `${plural(o.length, 'step', 'steps')} out, ${o.filter((e) => bad.has(e.to)).length} to a state where ${mark} is false.` : 'No step out.'}`;
    }
    let panel = null;
    if (pick !== null && byId.has(pick)) {
      const s = byId.get(pick);
      const o = outs.get(pick) || [];
      const breaks = !bad.has(pick) && o.some((e) => bad.has(e.to));
      panel = h('section', { class: 'ss-panel', 'aria-labelledby': `${uid}-ph` },
        h('h3', { id: `${uid}-ph`, tabindex: '-1', class: 'ss-ph' }, `State ${pick}`, init.has(pick) ? h('span', { class: 'tag-init', text: ' initial' }) : null, ' ', verdictOf(pick)),
        h('table', { class: 'sg-vt ss-vt' }, h('tbody', {}, data.vars.map((v) => h('tr', {}, h('th', { scope: 'row' }, h('code', { text: v })), h('td', {}, h('code', { text: fmt(s.v[v]) })))))),
        h('p', { class: 'lbl', text: o.length ? 'One step later (TLC’s successors)' : 'No step out' }),
        h('ul', { class: 'ss-succ' }, o.map((e) => {
          const t = byId.get(e.to);
          const ch = changes(data.vars, s, t).join(', ');
          const go = h('button', { type: 'button', class: 'ss-row', text: String(e.to), 'aria-label': `Go to state ${e.to}` });
          go.addEventListener('click', () => { pick = e.to; renderInduct(); document.getElementById(`${uid}-ph`)?.focus(); announce(fig, describe(e.to)); });
          return h('li', {}, h('span', { class: 'ss-act', text: e.action }), go, verdictOf(e.to), h('span', { class: 'ss-ch', text: ch || 'nothing changes' }));
        })),
        breaks ? h('p', { class: 'ss-cti' }, h('span', { 'aria-hidden': 'true', text: '! ' }), `${mark} is true here, and TLC found a step to a state where it is false. A state like this is why ${mark} on its own is not inductive.`) : null);
    }
    put(body,
      h('div', { class: 'lab-ctl' }, fseg, findBox),
      marks.length > 1 ? h('p', { class: 'small muted', text: `This run carries several marks: ${marks.join(', ')}. The lab shows ${mark}.` }) : null,
      h('div', { class: 'ss-ind' },
        h('div', {}, h('div', { class: 'table-wrap ss-tw' }, h('table', { class: 'state-table ss-table' },
          h('caption', { text: `${ids.length} of ${data.states.length} states. Up and down arrows move between the state buttons.` }),
          h('thead', {}, h('tr', {}, ['State', data.vars.join(' · '), `${mark} (TLC)`, 'Initial', 'Steps out'].map((t) => h('th', { scope: 'col', text: t })))),
          h('tbody', {}, rows))), more ? h('p', {}, more) : null),
        panel));
  }

  fig.querySelector('.lab-static').replaceWith(live);
  for (const el of fig.querySelectorAll('.lab-trace')) el.hidden = true;
  render();
  announce(fig, `${LABEL[mode]} mode. ${intro.textContent}${mode === 'grow' ? '' : ' Arrow keys move between items; press / to find a state.'}`);
}
