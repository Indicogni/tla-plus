// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Filmstrip & Shadow (AUTHORING.md §9.3, §9.4). A behavior is a filmstrip of
// state cards that ends in a looping tail; a step is a pair of adjacent cards.
//  - Frame rate (chapter 04): choose which variables you watch. A step that
//    changes only what you do not watch is a stuttering step at that frame rate,
//    and "drop repeated frames" shows the behavior a slower camera would film.
//  - Shadow (chapters 04 and 11): a cfg's ALIAS adds shadow_<v> fields, the
//    refinement mapping evaluated by TLC in every state. Each card carries its
//    shadow; "shadow only" shows the abstract behavior the mapping produces.
// The film is TLC's trace when there is one. Otherwise, or on request, the
// learner films a behavior by choosing steps from TLC's state graph. The lab
// compares values TLC computed; it never evaluates a spec or a property.
//
// Keyboard: Left/Right move between frames, Home/End jump to the ends, "/" focuses Find
// (Enter goes to the next frame that matches, Shift+Enter to the previous one), and the
// arrow keys move between the next-step choices when you film your own behavior.

const MAX_FRAMES = 1000;
const SHADOW = 'shadow_';

/* ------------------------------------------------------------------ */
/* Pure helpers (tested in site/test/filmstrip.test.mjs)               */
/* ------------------------------------------------------------------ */

const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);

/** For each step k (k >= 1): which watched and which unwatched variables changed. */
export function steps(states, frames, watched, all) {
  const out = [null];
  for (let k = 1; k < frames.length; k++) {
    const a = states.get(frames[k - 1].id).v, b = states.get(frames[k].id).v;
    const ch = all.filter((v) => !same(a[v], b[v]));
    const seen = ch.filter((v) => watched.includes(v));
    out.push({ seen, hidden: ch.filter((v) => !watched.includes(v)), stutter: seen.length === 0 });
  }
  return out;
}

/** Consecutive frames that look the same on the watched variables, as groups [first, last]. */
export function lowerRate(states, frames, watched) {
  const groups = [];
  frames.forEach((f, k) => {
    const g = groups[groups.length - 1];
    if (g && watched.every((v) => same(states.get(frames[g.first].id).v[v], states.get(f.id).v[v]))) g.last = k;
    else groups.push({ first: k, last: k });
  });
  return groups;
}

/** The film from TLC's trace: frames, and how it ends. */
export function fromTrace(data) {
  const byEdge = (a, b) => data.edges.find((e) => e.from === a && e.to === b)?.action || '';
  const frames = (data.trace || []).map((id, k, t) => ({ id, action: k ? byEdge(t[k - 1], id) : '' }));
  let tail = { kind: 'cut' };
  if (data.loopTo !== undefined && frames.length) {
    const last = frames[frames.length - 1].id;
    tail = last === data.loopTo ? { kind: 'stutter' } : { kind: 'loop', to: frames.findIndex((f) => f.id === data.loopTo), action: byEdge(last, data.loopTo) };
  }
  return { frames, tail };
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
  await loadCss(`${api.BASE}assets/labs/filmstrip.css`);
  try { build(fig, data, api); } catch {
    api.announce(fig, 'The interactive view could not start. The static view and its table are still here.');
  }
}

function build(fig, data, api) {
  const { h, fmt, announce } = api;
  const put = (el, ...kids) => el.replaceChildren(...kids.flat().filter((k) => k !== null && k !== undefined && k !== false && k !== ''));
  const uid = fig.id || 'fs';
  const states = new Map(data.states.map((s) => [s.id, s]));
  const shadowVars = data.vars.filter((v) => v.startsWith(SHADOW));
  const realVars = data.vars.filter((v) => !v.startsWith(SHADOW));
  const nameOf = (v) => (v.startsWith(SHADOW) ? v.slice(SHADOW.length) : v);
  const outs = new Map();
  for (const e of data.edges) {
    if (e.from === e.to) continue;
    const l = outs.get(e.from) || outs.set(e.from, []).get(e.from);
    if (!l.some((x) => x.to === e.to && x.action === e.action)) l.push(e);
  }
  const hasTrace = Array.isArray(data.trace) && data.trace.length > 0;

  let mode = shadowVars.length ? 'shadow' : 'rate';
  if (fig.dataset.mode === 'rate' || (fig.dataset.mode === 'shadow' && shadowVars.length)) mode = fig.dataset.mode;
  let watched = realVars.slice();
  let drop = false;          // frame rate: drop repeated frames
  let shadowOnly = false;    // shadow: show only the abstract behavior
  let film = hasTrace ? fromTrace(data) : { frames: [{ id: data.init[0], action: '' }], tail: null };
  let source = hasTrace ? 'tlc' : 'walk';
  let cur = 0;

  /* ---------- controls ---------- */
  const verdict = h('p', { class: 'verdict', hidden: !data.verdict || data.verdict.holds });
  if (data.verdict && !data.verdict.holds) verdict.append(h('span', { class: 'g', 'aria-hidden': 'true', text: '✗' }), `${data.verdict.name || data.verdict.kind} violated`);
  const about = h('p', { class: 'fs-about' });
  const modeSeg = h('div', { class: 'seg', role: 'group', 'aria-label': 'Mode' });
  const rateB = h('button', { type: 'button', text: 'Frame rate' });
  const shadowB = h('button', { type: 'button', text: 'Shadow' });
  modeSeg.append(rateB, shadowB);
  const watch = h('fieldset', { class: 'fs-watch' }, h('legend', { class: 'lbl', text: 'Watch' }));
  realVars.forEach((v) => {
    const c = h('input', { type: 'checkbox', id: `${uid}-w-${v}`, checked: true });
    c.addEventListener('change', () => {
      watched = realVars.filter((x) => document.getElementById(`${uid}-w-${x}`).checked);
      render(); speakFrame(cur, 'Watching ' + (watched.length ? watched.join(', ') : 'nothing') + '. ');
    });
    watch.append(h('label', { class: 'fs-check', for: c.id }, c, h('code', { text: v })));
  });
  const dropC = h('input', { type: 'checkbox', id: `${uid}-drop` });
  const dropL = h('label', { class: 'fs-check', for: dropC.id }, dropC, 'Drop repeated frames');
  dropC.addEventListener('change', () => { drop = dropC.checked; cur = 0; render(); announce(fig, summary()); });
  const showSeg = h('div', { class: 'seg', role: 'group', 'aria-label': 'Show' });
  const bothB = h('button', { type: 'button', text: 'Cards and shadows' });
  const onlyB = h('button', { type: 'button', text: 'Shadow only' });
  showSeg.append(bothB, onlyB);
  const rateCtl = h('div', { class: 'lab-ctl fs-ctl' }, watch, dropL);
  const shadowCtl = h('div', { class: 'lab-ctl fs-ctl' }, h('span', { class: 'lbl', text: 'Show' }), showSeg);
  const srcB = h('button', { type: 'button', class: 'btn', hidden: !hasTrace });
  const count = h('p', { class: 'fs-count' });
  const findIn = h('input', { type: 'search', class: 'num-in fs-find', id: `${uid}-find`, placeholder: `${nameOf(realVars[0] || '')} = `, autocomplete: 'off', spellcheck: 'false', 'aria-keyshortcuts': '/', 'aria-describedby': `${uid}-findn` });
  const findN = h('span', { class: 'small muted', id: `${uid}-findn` });
  const findRow = h('p', { class: 'fs-findr' }, h('label', { class: 'lbl', for: findIn.id, text: 'Find' }), findIn, findN);
  let hits = [];             // card indexes whose shown values match Find
  const strip = h('ol', { class: 'fs-strip', 'aria-label': 'The behavior, one frame per state. Left and right arrows move between frames, Home and End jump to the ends, slash finds a value.' });
  const next = h('div', { class: 'fs-next' });
  const live = h('div', { class: 'lab-live fs' },
    h('div', { class: 'fs-head' }, verdict, about),
    h('div', { class: 'lab-ctl' }, shadowVars.length ? modeSeg : null, srcB),
    rateCtl, shadowCtl, findRow, count, strip, next);

  rateB.addEventListener('click', () => { mode = 'rate'; cur = 0; render(); announce(fig, `Frame rate. ${summary()}`); });
  shadowB.addEventListener('click', () => { mode = 'shadow'; cur = 0; render(); announce(fig, `Shadow. ${summary()}`); });
  bothB.addEventListener('click', () => { shadowOnly = false; cur = 0; render(); announce(fig, summary()); });
  onlyB.addEventListener('click', () => { shadowOnly = true; cur = 0; render(); announce(fig, summary()); });
  srcB.addEventListener('click', () => {
    if (source === 'tlc') { source = 'walk'; film = { frames: [{ id: data.init[0], action: '' }], tail: null }; }
    else { source = 'tlc'; film = fromTrace(data); }
    cur = 0; render(); announce(fig, summary());
  });

  /* ---------- what is shown ---------- */
  const view = () => {
    if (mode === 'shadow') return shadowOnly ? { watched: shadowVars, drop: true } : { watched: realVars, drop: false };
    return { watched, drop };
  };
  // Cards: one per frame, or one per group of frames that look the same.
  const cards = () => {
    const v = view();
    const groups = v.drop ? lowerRate(states, film.frames, v.watched) : film.frames.map((_, k) => ({ first: k, last: k }));
    return groups;
  };

  function summary() {
    const n = film.frames.length;
    const g = cards().length;
    const v = view();
    const what = source === 'tlc' ? `TLC’s trace: ${n} ${n === 1 ? 'state' : 'states'}` : `Your behavior so far: ${n} ${n === 1 ? 'state' : 'states'}`;
    const rate = g < n ? `, filmed as ${g} ${g === 1 ? 'frame' : 'frames'} ${mode === 'shadow' ? 'of the shadow' : `when you watch ${v.watched.length ? v.watched.join(', ') : 'nothing'}`}` : '';
    return `${what}${rate}.`;
  }

  function render() {
    rateB.setAttribute('aria-pressed', String(mode === 'rate'));
    shadowB.setAttribute('aria-pressed', String(mode === 'shadow'));
    bothB.setAttribute('aria-pressed', String(!shadowOnly));
    onlyB.setAttribute('aria-pressed', String(shadowOnly));
    rateCtl.hidden = mode !== 'rate';
    shadowCtl.hidden = mode !== 'shadow';
    srcB.textContent = source === 'tlc' ? 'Film your own behavior' : 'Back to TLC’s trace';
    about.textContent = source === 'tlc'
      ? `TLC’s ${data.verdict && !data.verdict.holds ? 'counterexample' : 'trace'} for ${data.key || 'this model'}. Each card is a state; each pair of neighbours is a step.`
      : 'You choose each step from TLC’s state graph. Each card is a state; each pair of neighbours is a step.';
    const v = view();
    const groups = cards();
    const all = data.vars;
    const st = steps(states, film.frames, v.watched, all);
    cur = Math.min(cur, groups.length - 1);
    count.textContent = summary();
    put(strip);
    groups.forEach((g, k) => {
      const f = film.frames[g.first];
      const s = states.get(f.id).v;
      const prev = k ? states.get(film.frames[groups[k - 1].last].id).v : null;
      const into = k ? st[g.first] : null;
      const showVars = v.watched;
      const rows = showVars.map((name) => {
        const ch = prev && !same(prev[name], s[name]);
        return h('li', { class: ch ? 'fs-v ch' : 'fs-v' }, h('span', { class: 'fs-n', text: nameOf(name) }), ' ',
          ch ? [h('span', { class: 'fs-old', text: fmt(prev[name]) }), h('span', { 'aria-hidden': 'true', text: ' → ' }), h('span', { class: 'vh', text: ' becomes ' })] : h('span', { class: 'fs-eq', text: '= ' }),
          h('span', { class: 'fs-val', text: fmt(s[name]) }));
      });
      const hiddenN = mode === 'rate' ? realVars.length - showVars.length : 0;
      const stepTag = !k ? h('span', { class: 'fs-in', text: 'Start' })
        : g.first !== groups[k - 1].last + 1 ? null
        : mode === 'shadow' && !shadowOnly ? null
        : into.stutter ? h('span', { class: 'fs-in stut' }, h('span', { 'aria-hidden': 'true', text: '↻ ' }), `${f.action || 'step'}: a stutter here`)
        : h('span', { class: 'fs-in' }, h('span', { 'aria-hidden': 'true', text: '→ ' }), f.action || 'step');
      const merged = g.last > g.first ? h('p', { class: 'fs-many', text: `${g.last - g.first + 1} states look the same here: frames ${g.first + 1} to ${g.last + 1}` }) : null;
      let shadow = null;
      if (mode === 'shadow' && !shadowOnly && shadowVars.length) {
        const ps = k ? states.get(film.frames[g.first - 1].id).v : null;
        const moved = ps && shadowVars.some((x) => !same(ps[x], s[x]));
        shadow = h('div', { class: `fs-shadow${moved ? ' moved' : ''}` },
          h('p', { class: 'fs-sh' }, h('span', { class: 'lbl', text: 'Shadow' }), k ? h('span', { class: 'fs-st', text: moved ? 'moves' : 'stutters' }) : null),
          h('ul', { class: 'fs-vars' }, shadowVars.map((x) => {
            const ch = ps && !same(ps[x], s[x]);
            return h('li', { class: ch ? 'fs-v ch' : 'fs-v' }, h('span', { class: 'fs-n', text: nameOf(x) }), ' ',
              ch ? [h('span', { class: 'fs-old', text: fmt(ps[x]) }), h('span', { 'aria-hidden': 'true', text: ' → ' }), h('span', { class: 'vh', text: ' becomes ' })] : h('span', { class: 'fs-eq', text: '= ' }),
              h('span', { class: 'fs-val', text: fmt(s[x]) }));
          })));
      }
      const head = h('p', { class: 'fs-fh' }, h('span', { class: 'fs-k', text: g.last > g.first ? `Frames ${g.first + 1}–${g.last + 1}` : `Frame ${g.first + 1}` }),
        mode === 'shadow' && !shadowOnly && k ? h('span', { class: 'fs-act', text: f.action || '' }) : null);
      const li = h('li', { class: `fs-frame${into && into.stutter && mode === 'rate' ? ' stut' : ''}`, tabindex: '-1', 'data-k': k },
        stepTag, head, merged,
        h('ul', { class: 'fs-vars' }, rows),
        hiddenN ? h('p', { class: 'fs-hid', text: `${hiddenN} not watched${into && into.hidden.length && mode === 'rate' ? `: ${into.hidden.join(', ')} changed` : ''}` }) : null,
        shadow);
      li.addEventListener('click', () => go(k));
      li.addEventListener('focus', () => { if (cur !== k) go(k, false); });
      strip.append(li);
    });
    if (film.tail) strip.append(tailCard(film.tail, groups));
    renderNext();
    markHits(false);
    go(cur, false, false);
  }

  /* ---------- find (AUTHORING §9.6) ---------- */
  // A card matches when every comma-separated part of the query appears in what the card
  // shows: "name = value" for each variable on it, its action, and "frame k".
  function markHits(speak) {
    const q = findIn.value.trim().toLowerCase().replace(/\s+/g, ' ');
    const parts = q.split(/\s*,\s*/).filter(Boolean);
    const v = view();
    const vars = mode === 'shadow' && !shadowOnly ? [...v.watched, ...shadowVars] : v.watched;
    const groups = cards();
    hits = [];
    [...strip.querySelectorAll('.fs-frame')].forEach((li, k) => {
      const g = groups[k];
      const f = film.frames[g.first];
      const s = states.get(f.id).v;
      const text = [...vars.map((x) => `${nameOf(x)} = ${fmt(s[x])}`), f.action || '', `frame ${g.first + 1}`].join('\n').toLowerCase();
      const hit = parts.length > 0 && parts.every((p) => text.includes(p) || text.includes(p.replace(/"/g, '')));
      li.classList.toggle('hit', hit);
      li.querySelector('.fs-hit')?.remove();
      if (hit) { hits.push(k); li.prepend(h('span', { class: 'fs-hit' }, h('span', { 'aria-hidden': 'true', text: '◆ ' }), 'match')); }
    });
    findN.textContent = parts.length ? `${hits.length} of ${groups.length} ${groups.length === 1 ? 'frame matches' : 'frames match'}` : '';
    if (speak) announce(fig, parts.length ? `${findN.textContent}.${hits.length ? ' Enter goes to the next one.' : ''}` : 'Find cleared.');
  }
  findIn.addEventListener('input', () => markHits(true));
  findIn.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && findIn.value) { e.preventDefault(); findIn.value = ''; markHits(true); return; }
    if (e.key !== 'Enter') return;
    e.preventDefault();
    if (!hits.length) { announce(fig, findIn.value.trim() ? 'No frame matches.' : 'Type a value to find, such as x = 1.'); return; }
    const k = e.shiftKey ? [...hits].reverse().find((x) => x < cur) ?? hits[hits.length - 1] : hits.find((x) => x > cur) ?? hits[0];
    go(k, false);
    speakFrame(k, `Match ${hits.indexOf(k) + 1} of ${hits.length}. `);
  });
  api.slash(fig, findIn);

  function tailCard(t, groups) {
    const at = (idx) => groups.findIndex((g) => idx >= g.first && idx <= g.last) + 1;
    if (t.kind === 'stutter') return h('li', { class: 'fs-tail' }, h('p', { class: 'fs-in' }, h('span', { 'aria-hidden': 'true', text: '↻ ' }), 'Stutters forever'), h('p', { class: 'small', text: 'Nothing changes after the last frame, for ever: every later step is a stuttering step.' }));
    if (t.kind === 'loop') return h('li', { class: 'fs-tail' }, h('p', { class: 'fs-in' }, h('span', { 'aria-hidden': 'true', text: '↩ ' }), `${t.action ? `${t.action}: ` : ''}back to frame ${at(t.to)}`), h('p', { class: 'small', text: `The behavior goes round from frame ${at(t.to)} to here, for ever.` }));
    return h('li', { class: 'fs-tail cut' }, h('p', { class: 'fs-in', text: 'TLC stops here' }), h('p', { class: 'small', text: 'A behavior never ends. TLC prints the shortest prefix that shows the violation, and stops.' }));
  }

  /* ---------- filming your own behavior ---------- */
  function renderNext() {
    next.hidden = source !== 'walk';
    if (next.hidden) { put(next); return; }
    const frames = film.frames;
    const last = frames[frames.length - 1].id;
    const undo = h('button', { type: 'button', class: 'btn', text: 'Undo', disabled: frames.length < 2 && !film.tail });
    undo.addEventListener('click', () => { if (film.tail) film.tail = null; else frames.pop(); cur = Infinity; render(); focusCur(); announce(fig, summary()); });
    const restart = h('button', { type: 'button', class: 'btn', text: 'Start over' });
    restart.addEventListener('click', () => { film = { frames: [{ id: data.init[0], action: '' }], tail: null }; cur = 0; render(); announce(fig, 'Back to the first frame.'); });
    if (film.tail) { put(next, h('p', { class: 'small', text: 'This behavior is complete: it ends in a loop.' }), h('p', { class: 'tt-row' }, undo, restart)); return; }
    const choices = (outs.get(last) || []);
    const s = states.get(last).v;
    const buttons = choices.map((e) => {
      const t = states.get(e.to).v;
      const ch = realVars.filter((v) => !same(s[v], t[v])).map((v) => `${v} ${fmt(s[v])} → ${fmt(t[v])}`).join(', ');
      const b = h('button', { type: 'button', class: 'btn fs-choice' }, h('span', { class: 'fs-act', text: e.action }), ' ', h('span', { class: 'fs-diff', text: ch || 'only the shadow changes' }));
      b.addEventListener('click', () => { take(e); focusCur(); });
      return b;
    });
    const stut = h('button', { type: 'button', class: 'btn fs-choice' }, h('span', { class: 'fs-act', text: 'Stutter' }), ' ', h('span', { class: 'fs-diff', text: 'nothing changes' }));
    stut.addEventListener('click', () => { take({ to: last, action: '(stutter)' }); focusCur(); });
    const ten = h('button', { type: 'button', class: 'btn', text: 'Take 10 steps', disabled: !choices.length });
    ten.addEventListener('click', () => { for (let i = 0; i < 10 && !film.tail && frames.length < MAX_FRAMES; i++) { const c = outs.get(frames[frames.length - 1].id) || []; if (!c.length) break; take(c[0], false); } render(); focusCur(); announce(fig, summary()); });
    const forever = h('button', { type: 'button', class: 'btn', text: 'Stutter forever' });
    forever.addEventListener('click', () => { film.tail = { kind: 'stutter' }; render(); announce(fig, `The behavior now stutters forever after frame ${frames.length}.`); });
    put(next,
      h('p', { class: 'lbl', text: `Next step after frame ${frames.length}` }),
      choices.length ? null : h('p', { class: 'small muted', text: 'No step leaves this state except stuttering.' }),
      h('div', { class: 'fs-choices', role: 'group', 'aria-label': 'Next steps. Arrow keys move between them.' }, buttons, stut),
      h('p', { class: 'small muted', text: '“Take 10 steps” takes the first listed step each time.' }),
      h('p', { class: 'tt-row' }, ten, forever, undo, restart));
    api.rove([...buttons, stut]);
  }

  function take(e, redraw = true) {
    const frames = film.frames;
    if (frames.length >= MAX_FRAMES) { announce(fig, `The film stops at ${MAX_FRAMES} frames.`); return; }
    const seen = frames.findIndex((f) => f.id === e.to);
    if (e.action !== '(stutter)' && seen >= 0) {
      film.tail = { kind: 'loop', to: seen, action: e.action };
      if (redraw) { render(); announce(fig, `${e.action} leads back to the state of frame ${seen + 1}. The behavior loops from there for ever.`); }
      return;
    }
    frames.push({ id: e.to, action: e.action === '(stutter)' ? 'stutter' : e.action });
    if (redraw) { cur = Infinity; render(); speakFrame(cards().length - 1); }
  }

  /* ---------- moving between frames ---------- */
  function go(k, speak = true, move = true) {
    const items = [...strip.querySelectorAll('.fs-frame')];
    if (!items.length) return;
    cur = Math.max(0, Math.min(items.length - 1, k));
    items.forEach((li, j) => {
      li.classList.toggle('cur', j === cur);
      li.tabIndex = j === cur ? 0 : -1;
      if (j === cur) li.setAttribute('aria-current', 'step'); else li.removeAttribute('aria-current');
    });
    if (move) {
      const li = items[cur];
      const left = li.offsetLeft - strip.offsetLeft, right = left + li.offsetWidth;
      const behavior = api.reduced() ? 'auto' : 'smooth';
      if (left < strip.scrollLeft) strip.scrollTo({ left: left - 16, behavior });
      else if (right > strip.scrollLeft + strip.clientWidth) strip.scrollTo({ left: right - strip.clientWidth + 16, behavior });
    }
    if (speak) speakFrame(cur);
  }
  function focusCur() { const li = strip.querySelector('.fs-frame.cur'); if (li) li.focus({ preventScroll: true }); }
  function speakFrame(k, pre = '') {
    const groups = cards();
    const g = groups[k];
    if (!g) return;
    const f = film.frames[g.first];
    const s = states.get(f.id).v;
    const v = view();
    const prev = k ? states.get(film.frames[groups[k - 1].last].id).v : null;
    const ch = prev ? v.watched.filter((x) => !same(prev[x], s[x])) : [];
    const what = !k ? v.watched.map((x) => `${nameOf(x)} = ${fmt(s[x])}`).join(', ')
      : ch.length ? ch.map((x) => `${nameOf(x)} ${fmt(prev[x])} becomes ${fmt(s[x])}`).join(', ') : 'nothing you watch changes: a stuttering step';
    let sh = '';
    if (mode === 'shadow' && !shadowOnly && k) {
      const ps = states.get(film.frames[g.first - 1].id).v;
      sh = shadowVars.some((x) => !same(ps[x], s[x])) ? ' The shadow moves.' : ' The shadow stutters.';
    }
    announce(fig, `${pre}${g.last > g.first ? `Frames ${g.first + 1} to ${g.last + 1}` : `Frame ${g.first + 1}`} of ${film.frames.length}${k && f.action ? `, ${f.action}` : ''}: ${what}.${sh}`);
  }
  strip.addEventListener('keydown', (e) => {
    if (e.altKey || e.ctrlKey || e.metaKey) return;
    const n = strip.querySelectorAll('.fs-frame').length;
    const k = { ArrowRight: cur + 1, ArrowDown: cur + 1, ArrowLeft: cur - 1, ArrowUp: cur - 1, Home: 0, End: n - 1 }[e.key];
    if (k === undefined) return;
    e.preventDefault();
    go(k);
    focusCur();
  });

  fig.querySelector('.lab-static').replaceWith(live);
  // The build's static trace list duplicates the cards; keep the table.
  const staticTrace = fig.querySelector('.lab-trace');
  if (staticTrace) staticTrace.hidden = true;
  render();
  announce(fig, `${mode === 'shadow' ? 'Shadow mode' : 'Frame rate mode'}. ${summary()} Left and right arrows move between frames; press / to find a value.`);
}
