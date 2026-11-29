// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Shared lab runtime (budget: 30 KB gzipped with tla-value.js).
//  - lazy-loads each lab's JSON with IntersectionObserver
//  - mounts a lab module (assets/labs/<id>.js, export mount(figure, data, api))
//    or, when none exists yet, the generic Tier A viewer below
//  - gives modules one API: DOM builder, value formatting, live status,
//    keyboard helpers, reduced-motion flag
// Content is written with textContent only. No eval, no inline styles.

import { formatValue, parseValue, parseState } from './tla-value.js';

const BASE = '/learn/tla-plus/';
const reduced = () => window.matchMedia('(prefers-reduced-motion: reduce)').matches;
const narrow = () => window.matchMedia('(max-width: 760px)').matches;

export function h(tag, props = {}, ...kids) {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(props || {})) {
    if (v === false || v === null || v === undefined) continue;
    if (k === 'class') el.className = v;
    else if (k === 'text') el.textContent = v;
    else if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
    else el.setAttribute(k, v === true ? '' : v);
  }
  for (const c of kids.flat()) if (c !== null && c !== undefined && c !== false) el.append(c instanceof Node ? c : document.createTextNode(String(c)));
  return el;
}

export const fmt = (v) => { try { return formatValue(v); } catch { return JSON.stringify(v); } };

function statusOf(fig) {
  return fig.querySelector('.lab-status');
}
export function announce(fig, msg) {
  const s = statusOf(fig);
  if (s) s.textContent = msg;
}

/** Arrow-key walking over a list of focusable items (roving tabindex). Hidden or disabled items are skipped. */
export function rove(items, onMove) {
  const usable = (x) => x.isConnected && !x.disabled && !x.closest('[hidden]');
  items.forEach((el, k) => {
    el.tabIndex = k === 0 ? 0 : -1;
    el.addEventListener('keydown', (e) => {
      if (e.altKey || e.ctrlKey || e.metaKey) return;
      const vis = items.filter(usable);
      const at = vis.indexOf(el);
      if (at < 0) return;
      const n = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[e.key];
      let j = null;
      if (n) j = Math.max(0, Math.min(vis.length - 1, at + n));
      if (e.key === 'Home') j = 0;
      if (e.key === 'End') j = vis.length - 1;
      if (j === null) return;
      e.preventDefault();
      items.forEach((x) => { x.tabIndex = -1; });
      vis[j].tabIndex = 0;
      vis[j].focus();
      if (onMove) onMove(items.indexOf(vis[j]));
    });
  });
}

/** True when a key press on `t` types text, so "/" must reach the field rather than jump. */
export function typing(t) {
  if (!t || !t.tagName) return false;
  if (t.isContentEditable || t.tagName === 'TEXTAREA' || t.tagName === 'SELECT') return true;
  return t.tagName === 'INPUT' && !/^(checkbox|radio|button|submit|reset|range|file|color|image)$/i.test(t.type || 'text');
}

/**
 * "/" focuses the lab's find or filter control (AUTHORING §9.6), as in Trace Theater: from
 * anywhere in the figure, but never while the learner is typing or holds a modifier, and never
 * twice (a handler deeper in the lab that already took the key wins). `target` is the control,
 * or a function that returns it, or returns a sentence to announce when this view has nothing
 * to search.
 */
export function slash(fig, target) {
  fig.addEventListener('keydown', (e) => {
    if (e.key !== '/' || e.defaultPrevented || e.altKey || e.ctrlKey || e.metaKey || typing(e.target)) return;
    const el = typeof target === 'function' ? target() : target;
    if (typeof el === 'string') { e.preventDefault(); announce(fig, el); return; }
    if (!el || !el.isConnected || el.disabled || el.closest('[hidden]')) return;
    e.preventDefault();
    el.focus();
  });
}

export const api = { h, fmt, formatValue, parseValue, parseState, announce, rove, slash, typing, reduced, narrow, BASE };

/* ---------------- generic Tier A viewer ---------------- */

function changedVars(prev, cur) {
  return Object.keys(cur).filter((k) => !prev || fmt(prev[k]) !== fmt(cur[k]));
}

function mountTrace(fig, data) {
  const byId = new Map(data.states.map((s) => [s.id, s]));
  const steps = data.trace.map((id, k) => {
    const prev = k ? byId.get(data.trace[k - 1]).v : null;
    const s = byId.get(id);
    const action = k ? (data.edges.find((e) => e.from === data.trace[k - 1] && e.to === id)?.action || '') : 'Initial state';
    return { id, k, v: s.v, prev, action, changed: changedVars(prev, s.v) };
  });
  let cur = 0;
  let focusVar = '';
  const counter = h('span', { class: 'lbl' });
  const prevB = h('button', { type: 'button', class: 'btn', text: '← Previous' });
  const nextB = h('button', { type: 'button', class: 'btn', text: 'Next →' });
  const sel = h('select', { class: 'btn', 'aria-label': 'Focus on one variable' }, h('option', { value: '', text: 'All variables' }), data.vars.map((v) => h('option', { value: v, text: v })));
  const frames = h('ol', { class: 'frames', 'aria-label': 'Trace, one card per state' });
  const cards = steps.map((st) => {
    const lines = data.vars.filter((v) => !focusVar || v === focusVar).map((v) => h('div', { class: st.k && st.changed.includes(v) ? 'ch' : '' },
      `${v} = ${fmt(st.v[v])}`, st.k && st.changed.includes(v) ? h('span', { class: 'vh', text: ', changed' }) : null));
    return h('li', { class: 'frame', 'data-k': String(st.k) }, h('div', { class: 'lbl', text: `State ${st.k + 1}` }), h('div', { class: 'ta', text: st.action }), lines);
  });
  if (data.loopTo !== undefined) {
    const stutter = data.trace[data.trace.length - 1] === data.loopTo;
    cards.push(h('li', { class: 'frame', 'data-k': 'loop' }, h('div', { class: 'lbl', text: 'Loop' }), h('div', { class: 'ta', text: `${stutter ? 'stutters forever in' : 'back to'} state ${data.trace.indexOf(data.loopTo) + 1}` })));
  }
  frames.append(...cards);
  const paintVars = () => {
    cards.forEach((c, k) => {
      const st = steps[k];
      if (!st) return;
      [...c.querySelectorAll('div:not(.lbl):not(.ta)')].forEach((d) => { d.hidden = !!focusVar && !d.textContent.startsWith(`${focusVar} =`); });
    });
  };
  const go = (k, speak = true) => {
    cur = Math.max(0, Math.min(steps.length - 1, k));
    cards.forEach((c, j) => { c.classList.toggle('cur', j === cur); if (j === cur) c.setAttribute('aria-current', 'step'); else c.removeAttribute('aria-current'); });
    counter.textContent = `Step ${cur + 1} of ${steps.length}`;
    prevB.disabled = cur === 0;
    nextB.disabled = cur === steps.length - 1;
    cards[cur].scrollIntoView({ block: 'nearest', inline: 'nearest', behavior: reduced() ? 'auto' : 'smooth' });
    const st = steps[cur];
    const what = st.k ? st.changed.filter((v) => !focusVar || v === focusVar).map((v) => `${v} ${fmt(st.prev[v])} → ${fmt(st.v[v])}`).join(', ') || 'no change (stuttering)' : data.vars.map((v) => `${v} = ${fmt(st.v[v])}`).join(', ');
    if (speak) announce(fig, `State ${st.k + 1} of the trace: ${st.action}. ${what}.`);
  };
  prevB.addEventListener('click', () => go(cur - 1));
  nextB.addEventListener('click', () => go(cur + 1));
  sel.addEventListener('change', () => { focusVar = sel.value; paintVars(); go(cur); });
  const live = h('div', { class: 'lab-live', tabindex: '0', role: 'group', 'aria-label': 'Trace stepper. Left and right arrows move between states; slash focuses the variable filter.' },
    h('div', { class: 'lab-ctl' }, prevB, nextB, counter, sel), frames);
  live.addEventListener('keydown', (e) => {
    if (e.target === sel) return;
    if (e.key === 'ArrowRight') { e.preventDefault(); go(cur + 1); }
    if (e.key === 'ArrowLeft') { e.preventDefault(); go(cur - 1); }
    if (e.key === 'Home') { e.preventDefault(); go(0); }
    if (e.key === 'End') { e.preventDefault(); go(steps.length - 1); }
    if (e.key === '/') { e.preventDefault(); sel.focus(); }
  });
  fig.querySelector('.lab-static').replaceWith(live);
  go(0, false);
  announce(fig, `Trace loaded: ${steps.length} states. Use the arrow keys to step.`);
}

function mountTable(fig, data) {
  const details = fig.querySelector('.lab-text');
  const table = details && details.querySelector('table');
  if (!table) return;
  if (narrow() || data.states.length > 300) details.open = true;
  const input = h('input', { type: 'search', class: 'num-in', placeholder: 'Filter states', 'aria-label': 'Filter states by value (press / to focus)' });
  const rows = [...table.tBodies[0].rows];
  input.addEventListener('input', () => {
    const q = input.value.trim().toLowerCase();
    let n = 0;
    rows.forEach((r) => { const hit = !q || r.textContent.toLowerCase().includes(q); r.hidden = !hit; if (hit) n++; });
    announce(fig, q ? `${n} of ${rows.length} states match` : `${rows.length} states`);
  });
  details.prepend(input);
  fig.addEventListener('keydown', (e) => { if (e.key === '/' && e.target.tagName !== 'INPUT') { e.preventDefault(); details.open = true; input.focus(); } });
  announce(fig, `${data.states.length} states, ${data.edges.length} steps. Press / to filter.`);
}

async function load(fig) {
  if (fig.dataset.loaded) return;
  fig.dataset.loaded = '1';
  const src = fig.dataset.src || '';
  if (!src.startsWith(BASE)) return;
  try {
    const r = await fetch(src, { credentials: 'same-origin' });
    if (!r.ok) throw new Error(String(r.status));
    const data = await r.json();
    const mod = fig.dataset.module;
    if (mod && mod.startsWith(BASE)) {
      const m = await import(mod);
      m.mount(fig, data, api);
    } else if (fig.dataset.tier === 'A' && Array.isArray(data.trace) && data.trace.length) mountTrace(fig, data);
    else if (fig.dataset.tier === 'A') mountTable(fig, data);
  } catch {
    announce(fig, 'The interactive view could not load. The static view and its table are still here.');
  }
}

export function init() {
  const figs = [...document.querySelectorAll('.lab[data-src]')];
  if (!('IntersectionObserver' in window)) { figs.forEach(load); return; }
  const io = new IntersectionObserver((entries) => {
    for (const e of entries) if (e.isIntersecting) { io.unobserve(e.target); load(e.target); }
  }, { rootMargin: '300px 0px' });
  figs.forEach((f) => io.observe(f));
}
