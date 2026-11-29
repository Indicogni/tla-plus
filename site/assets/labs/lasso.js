// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Lasso Lab (AUTHORING.md §9.3, §9.4, §7.11 Tier B). Two views of one lasso:
//
//  - the timeline: a filmstrip of states, a stem, then a loop that repeats for
//    ever. The learner paints where two predicates, P and Q, hold, predicts
//    each operator row, and then asks the evaluator for its verdicts;
//  - the prefix judge: the same behavior cut after its first k states, and
//    what a judge who sees only that prefix can already decide.
//
// The evaluator never sees a spec, only the painted lasso, so it cannot
// disagree with TLC about one. Its fixture lassos (FIXTURES below) and every
// lasso of up to four states are cross-checked against TLC in CI: see
// site/test-fixtures/regen-lasso.mjs and site/test/lasso.test.mjs.
//
// The lasso itself comes from TLC (the lab data's trace and loopTo), from a
// fixture, or from the learner's own edits, and the lab always says which.
// Content is written with textContent only.

/* ------------------------------------------------------------------ */
/* Evaluator (pure; shared with the Node tests)                        */
/* ------------------------------------------------------------------ */

/** The operator rows of 09-02, in the order the lesson's table uses. */
export const OPS = [
  { id: 'now', f: 'P', read: 'P', when: 'P holds in the first state' },
  { id: 'always', f: '[]P', read: 'always P', when: 'P holds in every state, stem and loop' },
  { id: 'eventually', f: '<>P', read: 'eventually P', when: 'P holds in some state, stem or loop' },
  { id: 'inf', f: '[]<>P', read: 'always eventually P', when: 'P holds in at least one state of the loop' },
  { id: 'stable', f: '<>[]P', read: 'eventually always P', when: 'P holds in every state of the loop' },
  { id: 'leads', f: 'P ~> Q', read: 'P leads to Q', when: 'every P state has a Q state at or after it' },
];

/**
 * A lasso is { p: boolean[], q: boolean[], loop: number }: positions 0..n-1,
 * where the step after position n-1 goes back to position `loop`. A loop of
 * one state at the end (loop === n - 1) is a behavior that stutters for ever.
 */
export function checkLasso(l) {
  if (!l || !Array.isArray(l.p) || !Array.isArray(l.q)) throw new Error('a lasso needs p and q arrays');
  const n = l.p.length;
  if (n < 1 || n > 64) throw new Error('a lasso has 1 to 64 states');
  if (l.q.length !== n) throw new Error('p and q must have one entry per state');
  if (!Number.isInteger(l.loop) || l.loop < 0 || l.loop >= n) throw new Error('loop must be a position of the lasso');
  return n;
}

/** Positions the behavior visits from position i on (each at least once). */
function visited(n, loop, i) {
  const out = [];
  for (let j = Math.min(i, loop); j < n; j++) out.push(j);
  return out;
}

/**
 * Evaluate every operator row on a lasso. Returns { [op.id]: { holds, at } },
 * where `at[i]` is the truth of the formula on the suffix that starts at
 * position i, and `holds` is its truth on the whole behavior (at[0]).
 */
export function evaluate(l) {
  const n = checkLasso(l);
  const { p, q, loop } = l;
  const idx = [...Array(n).keys()];
  const vis = idx.map((i) => visited(n, loop, i));
  const some = (arr, i) => vis[i].some((j) => arr[j]);
  const every = (arr, i) => vis[i].every((j) => arr[j]);
  const loopPos = idx.slice(loop);
  const inf = loopPos.some((j) => p[j]);
  const stable = loopPos.every((j) => p[j]);
  const at = {
    now: idx.map((i) => !!p[i]),
    always: idx.map((i) => every(p, i)),
    eventually: idx.map((i) => some(p, i)),
    inf: idx.map(() => inf),
    stable: idx.map(() => stable),
    leads: idx.map((i) => vis[i].every((j) => !p[j] || some(q, j))),
  };
  return Object.fromEntries(OPS.map((o) => [o.id, { holds: at[o.id][0], at: at[o.id] }]));
}

/** The first k positions of the infinite behavior, going round the loop. */
export function unroll(l, k) {
  const n = checkLasso(l);
  const out = [];
  let i = 0;
  while (out.length < k) { out.push(i); i = i === n - 1 ? l.loop : i + 1; }
  return out;
}

/**
 * The prefix judge: what the first k states (k >= 1) already decide, whatever
 * states come after them. 'violated' or 'satisfied' when every continuation
 * agrees, 'open' when some continuation could go either way.
 */
export function judgePrefix(l, k) {
  const P = unroll(l, Math.max(1, k)).map((j) => !!l.p[j]);
  return {
    now: P[0] ? 'satisfied' : 'violated',
    always: P.includes(false) ? 'violated' : 'open',
    eventually: P.includes(true) ? 'satisfied' : 'open',
    inf: 'open',
    stable: 'open',
    leads: 'open',
  };
}

const T = true, F = false;
/**
 * Example lassos. Each one is cross-checked against TLC (see the file
 * header); the test fails if this list and the recorded TLC verdicts drift.
 */
export const FIXTURES = [
  { id: 'settles', title: 'P from the third state on', p: [F, F, T, T, T], q: [F, T, F, F, F], loop: 2 },
  { id: 'flicker', title: 'P flickers in the loop', p: [F, T, F, T, F], q: [F, F, F, F, T], loop: 1 },
  { id: 'once', title: 'P once, in the stem', p: [F, T, F, F], q: [F, F, F, F], loop: 2 },
  { id: 'loop-unanswered', title: 'A P in the loop that no Q answers', p: [T, F, F, T, F], q: [F, T, F, F, F], loop: 3 },
  { id: 'loop-answered', title: 'Q answers P round the loop', p: [F, F, T, F, F, F], q: [F, F, F, F, T, F], loop: 2 },
  { id: 'stutter', title: 'Stops, and stutters for ever', p: [T, T, F], q: [F, T, F], loop: 2 },
  { id: 'single', title: 'One state, for ever', p: [T], q: [F], loop: 0 },
  { id: 'dies', title: 'A last P, then dark for ever', p: [F, T, F, T, F, F], q: [F, F, T, F, F, F], loop: 5 },
  { id: 'never', title: 'P never holds', p: [F, F, F], q: [F, T, F], loop: 1 },
];

/** Where a TLC lasso loops back to, as a position in its trace (or null). */
export function loopIndex(trace, loopTo) {
  if (!Array.isArray(trace) || !trace.length || loopTo === undefined || loopTo === null) return null;
  if (loopTo === trace[trace.length - 1]) return trace.length - 1; // stutters for ever in the last state
  const k = trace.indexOf(loopTo);
  return k < 0 ? null : k;
}

/** One level of variable paths: x, r.f, f[k], s[i]. Values are read, never evaluated. */
export function paths(vars, states, fmt) {
  const out = [];
  const seen = new Set();
  const add = (label, get) => { if (!seen.has(label)) { seen.add(label); out.push({ label, get }); } };
  for (const v of vars) {
    add(v, (st) => st[v]);
    for (const st of states) {
      const x = st[v];
      if (x && typeof x === 'object') {
        if (x.rec) for (const f of Object.keys(x.rec)) add(`${v}.${f}`, (s) => s[v]?.rec?.[f]);
        if (x.fn) for (const [k] of x.fn) { const kk = fmt(k); add(`${v}[${kk}]`, (s) => s[v]?.fn?.find(([k2]) => fmt(k2) === kk)?.[1]); }
        if (x.seq) x.seq.forEach((_, i) => add(`${v}[${i + 1}]`, (s) => s[v]?.seq?.[i]));
      }
    }
  }
  return out;
}

/* ------------------------------------------------------------------ */
/* View                                                                 */
/* ------------------------------------------------------------------ */

const VERB = { violated: 'already violated', satisfied: 'already satisfied', open: 'cannot tell yet' };
const VERB_G = { violated: '✗', satisfied: '✓', open: '?' };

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
  await loadCss(`${api.BASE}assets/labs/lasso.css`);
  try { build(fig, data, api); } catch (e) {
    api.announce(fig, 'The interactive view could not start. The static view and its table are still here.');
  }
}

function build(fig, data, api) {
  const { h, announce, fmt } = api;
  const uid = fig.id || 'lasso';
  const byId = new Map((data.states || []).map((s) => [s.id, s]));
  const tlcTrace = Array.isArray(data.trace) ? data.trace.filter((id) => byId.has(id)) : [];
  const tlcLoop = loopIndex(tlcTrace, data.loopTo);
  const actionFor = (a, b) => (data.edges || []).find((e) => e.from === a && e.to === b)?.action || '';

  /* ---------- the lasso being painted ---------- */
  // states[i] is the TLC state shown at position i, or null for a painted position.
  let L = null;
  let source = 'tlc';
  let names = { p: 'P', q: 'Q' };
  let revealed = false;
  let lastVerdicts = null;
  const calls = Object.fromEntries(OPS.map((o) => [o.id, '']));

  function fromTlc() {
    const n = tlcTrace.length;
    return { p: Array(n).fill(false), q: Array(n).fill(false), loop: tlcLoop ?? n - 1, states: tlcTrace.map((id) => byId.get(id)) };
  }
  function fromFixture(fx) {
    return { p: fx.p.slice(), q: fx.q.slice(), loop: fx.loop, states: fx.p.map(() => null) };
  }

  /* ---------- controls ---------- */
  const verdict = h('p', { class: 'verdict ls-tlc' });
  const srcSel = h('select', { class: 'btn ls-src', id: `${uid}-src`, 'aria-keyshortcuts': '/' });
  if (tlcTrace.length) srcSel.append(h('option', { value: 'tlc', text: tlcLoop === null ? 'TLC’s trace (no loop)' : 'TLC’s lasso' }));
  FIXTURES.forEach((fx) => srcSel.append(h('option', { value: `fx:${fx.id}`, text: `Example: ${fx.title}` })));
  srcSel.append(h('option', { value: 'blank', text: 'A blank lasso of four states' }));
  const srcNote = h('p', { class: 'ls-note muted small' });

  const nameP = h('input', { type: 'text', class: 'ls-name', id: `${uid}-np`, maxlength: '40', value: 'P', autocomplete: 'off', spellcheck: 'false' });
  const nameQ = h('input', { type: 'text', class: 'ls-name', id: `${uid}-nq`, maxlength: '40', value: 'Q', autocomplete: 'off', spellcheck: 'false' });

  // Fill a row from a variable's value in TLC's states (a lookup, not an evaluation).
  const allStates = tlcTrace.map((id) => byId.get(id).v);
  const pathList = tlcTrace.length ? paths(data.vars || [], allStates, fmt) : [];
  const pathSel = h('select', { class: 'btn', id: `${uid}-path`, 'aria-keyshortcuts': '/' }, pathList.map((p, k) => h('option', { value: String(k), text: p.label })));
  const valSel = h('select', { class: 'btn', id: `${uid}-val`, 'aria-label': 'Value' });
  const fillP = h('button', { type: 'button', class: 'btn', text: 'Paint P there' });
  const fillQ = h('button', { type: 'button', class: 'btn', text: 'Paint Q there' });
  const fill = h('div', { class: 'ls-fill' },
    h('label', { class: 'lbl', for: pathSel.id, text: 'Where' }), pathSel,
    h('span', { 'aria-hidden': 'true', text: '=' }), h('span', { class: 'vh', text: 'equals' }), valSel, fillP, fillQ);

  const addB = h('button', { type: 'button', class: 'btn', text: 'Add a state' });
  const delB = h('button', { type: 'button', class: 'btn', text: 'Remove the last state' });
  const loopSel = h('select', { class: 'btn', id: `${uid}-loop` });
  const clearB = h('button', { type: 'button', class: 'btn', text: 'Clear P and Q' });

  const strip = h('div', { class: 'ls-strip', role: 'group', 'aria-label': 'The lasso, one card per state. Left and right arrows move between states, up and down between P and Q; Space toggles; the P and Q keys toggle the focused state; slash finds states by a variable’s value.' });
  const opsBody = h('tbody');
  const opsHeadRow = h('tr');
  const opsTable = h('table', { class: 'ls-ops' }, h('caption', { text: 'Each formula on this lasso. Make your call, then judge.' }), h('thead', {}, opsHeadRow), opsBody);
  const judgeB = h('button', { type: 'button', class: 'btn primary', text: 'Judge my calls' });
  const hideB = h('button', { type: 'button', class: 'btn', text: 'Hide the verdicts', hidden: true });
  const score = h('p', { class: 'ls-score', hidden: true });

  const kIn = h('input', { type: 'range', id: `${uid}-k`, min: '1', max: '8', value: '1', class: 'ls-range' });
  const kOut = h('output', { for: kIn.id, class: 'lbl' });
  const prefixStrip = h('ol', { class: 'ls-prefix', 'aria-label': 'The prefix the judge sees' });
  const prefixList = h('ul', { class: 'ls-judge' });

  /* ---------- rendering ---------- */
  const posName = (i) => `state ${i + 1}`;
  const isStutter = () => L.loop === L.p.length - 1;
  const toggleName = (row, i) => ` in ${posName(i)}${row === 'p' && names.p !== 'P' ? ` (${names.p})` : ''}${row === 'q' && names.q !== 'Q' ? ` (${names.q})` : ''}`;
  const valueLine = (st) => (data.vars || []).map((v) => `${v} = ${fmt(st.v[v])}`).join(', ');

  function renderSource() {
    fill.hidden = source !== 'tlc';
    verdict.hidden = source !== 'tlc' || !data.verdict;
    if (data.verdict) {
      const v = data.verdict;
      verdict.replaceChildren(h('span', { class: 'g', 'aria-hidden': 'true', text: v.holds ? '✓' : '✗' }),
        `TLC: ${v.kind === 'pass' || (v.holds && !v.name) ? 'no violation found' : `${v.name || v.kind} ${v.holds ? 'holds' : 'violated'}`}${tlcLoop !== null && !v.holds ? ' · loop' : ''}`);
      verdict.className = `verdict ls-tlc ${v.holds ? 'holds' : 'violated'}`;
    }
    let note;
    if (source === 'tlc') {
      note = tlcLoop === null
        ? 'TLC printed a finite trace, not a lasso: a safety counterexample stops at the bad state. The loop below is your choice; it is not TLC’s.'
        : `This is the behavior TLC printed for ${data.verdict?.name || data.key}: ${tlcTrace.length} states, then back to state ${tlcLoop + 1}. P and Q are yours to paint.`;
    } else if (source === 'edited') note = 'Your own lasso. The evaluator is exact on any lasso, and checked against TLC on the examples and on every lasso of up to four states.';
    else note = 'An example lasso, checked against TLC in CI. Paint it further, or change its shape.';
    srcNote.textContent = note;
  }

  function renderStrip() {
    const n = L.p.length;
    strip.replaceChildren();
    const cards = [];
    const stem = h('ol', { class: 'ls-seg ls-stem', 'aria-label': L.loop ? `Stem: states 1 to ${L.loop}` : 'No stem: the loop starts in the first state' });
    const loop = h('ol', { class: 'ls-seg ls-loop', 'aria-label': isStutter() ? `Loop: state ${n} stutters for ever` : `Loop: states ${L.loop + 1} to ${n}, repeated for ever` });
    for (let i = 0; i < n; i++) {
      const st = L.states[i];
      const btn = (row) => {
        const on = L[row][i];
        const b = h('button', { type: 'button', class: `ls-t ls-${row}${on ? ' on' : ''}`, 'aria-pressed': on ? 'true' : 'false', 'data-row': row, 'data-i': String(i), tabindex: '-1' },
          h('span', { class: 'ls-g', 'aria-hidden': 'true', text: on ? '●' : '○' }), h('span', { text: ` ${row.toUpperCase()}` }), h('span', { class: 'vh', text: toggleName(row, i) }));
        b.addEventListener('click', () => toggle(row, i));
        return b;
      };
      const card = h('li', { class: `ls-card${i >= L.loop ? ' in-loop' : ''}` },
        h('div', { class: 'ls-k', text: `State ${i + 1}` }),
        st ? h('div', { class: 'ls-act', text: i === 0 ? 'Initial state' : (actionFor(L.states[i - 1]?.id, st.id) || '') }) : null,
        st ? h('div', { class: 'ls-v', text: valueLine(st) }) : h('div', { class: 'ls-v muted', text: 'painted' }),
        h('div', { class: 'ls-tg' }, btn('p'), btn('q')));
      cards.push(card);
      (i < L.loop ? stem : loop).append(card);
    }
    if (L.loop) strip.append(h('div', { class: 'ls-part' }, h('p', { class: 'lbl', text: 'Stem · once' }), stem));
    const back = h('p', { class: 'ls-back' }, h('span', { 'aria-hidden': 'true', text: '↩ ' }), isStutter() ? `stutters for ever in state ${n}` : `back to state ${L.loop + 1}, for ever`);
    // A faded copy of the loop's first states: the tail that never ends. Hidden from screen readers; the label says it.
    const ghost = h('ol', { class: 'ls-ghost', 'aria-hidden': 'true' });
    for (let j = L.loop; j < Math.min(n, L.loop + 3); j++) ghost.append(h('li', { class: 'ls-card ghost' }, h('div', { class: 'ls-k', text: `State ${j + 1}` }), h('div', { class: 'ls-gl', text: `${L.p[j] ? '●' : '○'} P  ${L.q[j] ? '●' : '○'} Q` })));
    ghost.append(h('li', { class: 'ls-more', text: '…' }));
    strip.append(h('div', { class: 'ls-part ls-loopbox' }, h('p', { class: 'lbl', text: 'Loop · for ever' }), loop, back), ghost);
    // Roving focus over the toggles.
    const tgl = [...strip.querySelectorAll('.ls-t')];
    const target = tgl.find((b) => b.dataset.row === focusAt.row && Number(b.dataset.i) === focusAt.i) || tgl[0];
    if (target) target.tabIndex = 0;
    return cards;
  }

  let focusAt = { row: 'p', i: 0 };
  strip.addEventListener('keydown', (e) => {
    const b = e.target.closest('.ls-t');
    if (!b) return;
    const n = L.p.length;
    let { row } = b.dataset;
    let i = Number(b.dataset.i);
    switch (e.key) {
      case 'ArrowRight': i = Math.min(n - 1, i + 1); break;
      case 'ArrowLeft': i = Math.max(0, i - 1); break;
      case 'ArrowUp': row = 'p'; break;
      case 'ArrowDown': row = 'q'; break;
      case 'Home': i = 0; break;
      case 'End': i = n - 1; break;
      case 'p': case 'P': toggle('p', i); e.preventDefault(); return;
      case 'q': case 'Q': toggle('q', i); e.preventDefault(); return;
      default: return;
    }
    e.preventDefault();
    focusTo(row, i);
  });
  strip.addEventListener('focusin', (e) => {
    const b = e.target.closest('.ls-t');
    if (!b) return;
    focusAt = { row: b.dataset.row, i: Number(b.dataset.i) };
    strip.querySelectorAll('.ls-t').forEach((x) => { x.tabIndex = x === b ? 0 : -1; });
  });
  function focusTo(row, i) {
    const b = strip.querySelector(`.ls-t[data-row="${row}"][data-i="${i}"]`);
    if (b) b.focus();
  }

  function toggle(row, i) {
    L[row][i] = !L[row][i];
    focusAt = { row, i };
    const wasFocused = strip.contains(document.activeElement);
    update(`${row.toUpperCase()} is now ${L[row][i] ? 'true' : 'false'} in ${posName(i)}.`);
    if (wasFocused) focusTo(row, i);
  }

  function renderOps() {
    const n = L.p.length;
    const ev = evaluate(L);
    opsHeadRow.replaceChildren(h('th', { scope: 'col', text: 'Formula' }), h('th', { scope: 'col', text: 'Your call' }), h('th', { scope: 'col', text: 'Verdict' }),
      ...[...Array(n).keys()].map((i) => h('th', { scope: 'col', class: `ls-c${i >= L.loop ? ' in-loop' : ''}` }, h('span', { 'aria-hidden': 'true', text: String(i + 1) }), h('span', { class: 'vh', text: `from state ${i + 1}` }))));
    opsBody.replaceChildren(...OPS.map((o) => {
      const sel = h('select', { class: 'btn ls-call', 'aria-label': `Your call for ${o.f}, read ${o.read}` },
        h('option', { value: '', text: '—' }), h('option', { value: 'holds', text: 'holds' }), h('option', { value: 'fails', text: 'fails' }));
      sel.value = calls[o.id];
      sel.addEventListener('change', () => { calls[o.id] = sel.value; if (revealed) renderScore(); });
      const r = ev[o.id];
      const cell = revealed
        ? h('td', { class: `ls-vd ${r.holds ? 'holds' : 'fails'}` }, h('span', { class: 'g', 'aria-hidden': 'true', text: r.holds ? '✓ ' : '✗ ' }), r.holds ? 'holds' : 'fails',
          calls[o.id] ? h('span', { class: `ls-mine ${(calls[o.id] === 'holds') === r.holds ? 'right' : 'wrong'}`, text: (calls[o.id] === 'holds') === r.holds ? ' · your call' : ' · not your call' }) : null)
        : h('td', { class: 'ls-vd muted', text: 'hidden' });
      const cells = [...Array(n).keys()].map((i) => (revealed
        ? h('td', { class: `ls-c${i >= L.loop ? ' in-loop' : ''}${r.at[i] ? ' t' : ' f'}` }, h('span', { 'aria-hidden': 'true', text: r.at[i] ? '●' : '○' }), h('span', { class: 'vh', text: r.at[i] ? 'true' : 'false' }))
        : h('td', { class: `ls-c${i >= L.loop ? ' in-loop' : ''}` }, h('span', { 'aria-hidden': 'true', text: '·' }), h('span', { class: 'vh', text: 'hidden' }))));
      return h('tr', {}, h('th', { scope: 'row' }, h('code', { text: o.f }), h('span', { class: 'ls-read', text: o.read })), h('td', {}, sel), cell, ...cells);
    }));
    return ev;
  }

  function renderScore() {
    const ev = evaluate(L);
    const made = OPS.filter((o) => calls[o.id]);
    const right = made.filter((o) => (calls[o.id] === 'holds') === ev[o.id].holds);
    score.hidden = false;
    score.textContent = made.length
      ? `${right.length} of your ${made.length} calls match the evaluator. A cell reads ● where the formula holds on the behavior from that state on; column 1 is the whole behavior.`
      : 'You made no calls. A cell reads ● where the formula holds on the behavior from that state on; column 1 is the whole behavior.';
  }

  function renderPrefix() {
    const n = L.p.length;
    const maxK = Math.max(n + 2 * (n - L.loop), n + 2);
    kIn.max = String(maxK);
    if (Number(kIn.value) > maxK) kIn.value = String(maxK);
    const k = Number(kIn.value);
    kOut.textContent = `${k} state${k === 1 ? '' : 's'}`;
    const pos = unroll(L, k);
    prefixStrip.replaceChildren(...pos.map((j, s) => h('li', { class: `ls-pc${j >= L.loop ? ' in-loop' : ''}` },
      h('span', { class: 'ls-k', text: `${s + 1}` }), h('span', { class: 'vh', text: `: state ${j + 1},` }),
      h('span', { class: 'ls-gl' }, h('span', { 'aria-hidden': 'true', text: `${L.p[j] ? '●' : '○'}P ${L.q[j] ? '●' : '○'}Q` }), h('span', { class: 'vh', text: ` P ${L.p[j] ? 'true' : 'false'}, Q ${L.q[j] ? 'true' : 'false'}` })))),
    h('li', { class: 'ls-more', 'aria-hidden': 'true', text: '… ?' }));
    const j = judgePrefix(L, k);
    prefixList.replaceChildren(...OPS.map((o) => h('li', { class: `ls-jv ${j[o.id]}` },
      h('span', { class: 'g', 'aria-hidden': 'true', text: VERB_G[j[o.id]] }), ' ', h('code', { text: o.f }), ` ${VERB[j[o.id]]}`)));
    return j;
  }

  function renderShape() {
    const n = L.p.length;
    loopSel.replaceChildren(...[...Array(n).keys()].map((i) => h('option', { value: String(i), text: i === n - 1 ? `state ${i + 1} (stutters for ever)` : `state ${i + 1}` })));
    loopSel.value = String(L.loop);
    delB.disabled = n <= 1;
    addB.disabled = n >= 12;
  }

  function renderVals() {
    const p = pathList[Number(pathSel.value)];
    if (!p) return;
    const vals = [...new Set(allStates.map((s) => { const x = p.get(s); return x === undefined ? null : fmt(x); }).filter((x) => x !== null))];
    valSel.replaceChildren(...vals.map((v) => h('option', { value: v, text: v })));
  }

  function update(msg) {
    renderSource();
    renderStrip();
    renderShape();
    const ev = renderOps();
    renderPrefix();
    if (revealed) renderScore();
    let flips = '';
    if (revealed && lastVerdicts) {
      const changed = OPS.filter((o) => lastVerdicts[o.id] !== ev[o.id].holds);
      if (changed.length) flips = ` Now ${changed.map((o) => `${o.f} ${ev[o.id].holds ? 'holds' : 'fails'}`).join(', ')}.`;
    }
    lastVerdicts = Object.fromEntries(OPS.map((o) => [o.id, ev[o.id].holds]));
    if (msg) announce(fig, msg + flips);
  }

  function load(value) {
    if (value === 'tlc') { L = fromTlc(); source = 'tlc'; }
    else if (value === 'blank') { L = { p: [F, F, F, F], q: [F, F, F, F], loop: 2, states: [null, null, null, null] }; source = 'edited'; }
    else { const fx = FIXTURES.find((x) => `fx:${x.id}` === value); L = fromFixture(fx); source = 'fixture'; }
    focusAt = { row: 'p', i: 0 };
  }
  function edited() {
    if (source === 'edited') return;
    source = 'edited';
    L.states = L.states.map(() => null);
    if (![...srcSel.options].some((o) => o.value === 'edited')) srcSel.append(h('option', { value: 'edited', text: 'Your own lasso' }));
    srcSel.value = 'edited';
  }

  /* ---------- events ---------- */
  srcSel.addEventListener('change', () => {
    if (srcSel.value === 'edited') return;
    load(srcSel.value);
    update(`${srcSel.selectedOptions[0].textContent}: ${L.p.length} states, the loop starts at state ${L.loop + 1}.`);
  });
  const rename = () => {
    names = { p: nameP.value.trim() || 'P', q: nameQ.value.trim() || 'Q' };
    fillP.textContent = `Paint ${names.p === 'P' ? 'P' : `P (${names.p})`} there`;
    fillQ.textContent = `Paint ${names.q === 'Q' ? 'Q' : `Q (${names.q})`} there`;
    // Relabel in place: a change event fires as focus leaves the field, and re-rendering the
    // strip then would drop the focus that is arriving on a toggle.
    strip.querySelectorAll('.ls-t').forEach((b) => { b.querySelector('.vh').textContent = toggleName(b.dataset.row, Number(b.dataset.i)); });
  };
  nameP.addEventListener('change', rename);
  nameQ.addEventListener('change', rename);
  pathSel.addEventListener('change', renderVals);
  const fillRow = (row) => {
    const p = pathList[Number(pathSel.value)];
    if (!p || source !== 'tlc') return;
    L[row] = L.states.map((st) => { const x = p.get(st.v); return x !== undefined && fmt(x) === valSel.value; });
    const k = L[row].filter(Boolean).length;
    update(`${row.toUpperCase()} now holds where ${p.label} = ${valSel.value}: ${k} of ${L.p.length} states.`);
  };
  fillP.addEventListener('click', () => fillRow('p'));
  fillQ.addEventListener('click', () => fillRow('q'));
  addB.addEventListener('click', () => { edited(); L.p.push(false); L.q.push(false); L.states.push(null); update(`Added state ${L.p.length}. It is part of the loop.`); });
  delB.addEventListener('click', () => {
    edited();
    L.p.pop(); L.q.pop(); L.states.pop();
    if (L.loop > L.p.length - 1) L.loop = L.p.length - 1;
    update(`Removed the last state. The lasso has ${L.p.length} states.`);
  });
  loopSel.addEventListener('change', () => { edited(); L.loop = Number(loopSel.value); update(`The loop now starts at state ${L.loop + 1}.`); });
  clearB.addEventListener('click', () => { L.p.fill(false); L.q.fill(false); update('P and Q are false everywhere.'); });
  judgeB.addEventListener('click', () => {
    revealed = true;
    hideB.hidden = false;
    const ev = evaluate(L);
    renderOps();
    renderScore();
    lastVerdicts = Object.fromEntries(OPS.map((o) => [o.id, ev[o.id].holds]));
    announce(fig, `Verdicts: ${OPS.map((o) => `${o.f} ${ev[o.id].holds ? 'holds' : 'fails'}`).join(', ')}. ${score.textContent.split('.')[0]}.`);
  });
  hideB.addEventListener('click', () => { revealed = false; hideB.hidden = true; score.hidden = true; renderOps(); announce(fig, 'Verdicts hidden. Repaint, make new calls, and judge again.'); judgeB.focus(); });
  kIn.addEventListener('input', () => {
    const j = renderPrefix();
    const k = Number(kIn.value);
    announce(fig, `The judge sees ${k} state${k === 1 ? '' : 's'}: ${OPS.map((o) => `${o.f} ${VERB[j[o.id]]}`).join(', ')}.`);
  });

  // "/" (AUTHORING §9.6): find TLC's states by a variable's value ("Where … ="). An example or
  // edited lasso has no values to look up, so "/" goes to the lasso picker instead.
  api.slash(fig, () => (!fill.hidden && pathList.length ? pathSel : srcSel));

  /* ---------- assemble ---------- */
  const live = h('div', { class: 'lab-live ls' },
    h('div', { class: 'ls-head' }, verdict, h('span', { class: 'ls-f' }, h('label', { class: 'lbl', for: srcSel.id, text: 'Lasso' }), srcSel)),
    srcNote,
    h('div', { class: 'ls-names' },
      h('span', { class: 'ls-f' }, h('label', { class: 'lbl', for: nameP.id, text: 'P means' }), nameP),
      h('span', { class: 'ls-f' }, h('label', { class: 'lbl', for: nameQ.id, text: 'Q means' }), nameQ),
      h('span', { class: 'muted small', text: 'Names are notes for you. The evaluator reads only where you paint ●.' })),
    pathList.length ? fill : null,
    strip,
    h('details', { class: 'ls-edit' }, h('summary', { text: 'Change the lasso’s shape' }),
      h('div', { class: 'lab-ctl' }, addB, delB, h('span', { class: 'ls-f' }, h('label', { class: 'lbl', for: loopSel.id, text: 'Loop starts at' }), loopSel), clearB)),
    h('h3', { class: 'ls-h', text: 'Timeline: every formula, from every state' }),
    h('div', { class: 'ls-scroll' }, opsTable),
    h('p', { class: 'tt-row' }, judgeB, hideB), score,
    h('h3', { class: 'ls-h', text: 'The prefix judge' }),
    h('p', { class: 'ls-note small', text: 'Show the judge only the first k states of this behavior. A row is decided only when every possible continuation agrees, whatever this lasso does next.' }),
    h('p', { class: 'ls-k-row' }, h('label', { class: 'lbl', for: kIn.id, text: 'States shown' }), kIn, kOut),
    h('div', { class: 'ls-scroll' }, prefixStrip),
    prefixList,
    h('p', { class: 'ls-note muted small', text: 'The evaluator never reads a spec, only the lasso you see. TLC remains the judge of your spec.' }));

  load(tlcTrace.length ? 'tlc' : `fx:${FIXTURES[0].id}`);
  srcSel.value = tlcTrace.length ? 'tlc' : `fx:${FIXTURES[0].id}`;
  kIn.value = String(L.p.length);
  renderVals();
  update();
  fig.querySelector('.lab-static').replaceWith(live);
  announce(fig, tlcTrace.length
    ? `TLC’s lasso: ${L.p.length} states, ${isStutter() ? 'then it stutters for ever' : `then back to state ${L.loop + 1}`}. Paint P and Q on the cards (arrow keys move, Space toggles), make your calls, then judge. Press / to find states by a variable’s value.`
    : 'An example lasso. Paint P and Q on the cards (arrow keys move, Space toggles), make your calls, then judge. Press / to choose another lasso.');
}
