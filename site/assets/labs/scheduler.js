// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Scheduler Game (AUTHORING.md §9.3, §9.4, §7.11). The learner plays the
// hostile scheduler on TLC's state graph: they choose every step, close a
// loop, and see whether the fairness rules they switched on throw that loop
// out. Fair strongly connected components are shaded with patterns, and the
// timeline shades each action's enabled band along the learner's path.
//
// ENABLED rule (§7.11): an action is enabled in a state exactly when the
// state has an outgoing edge with that action's label to a different state.
// Fairness is chosen per action family (the label before "("); WF or SF on a
// family means one condition per action label of that family, which is what
// "\A p \in Procs : WF_vars(Acquire(p))" says. "Next" is the whole next-state
// relation. The fair-component computation is cross-checked against TLC for
// every combination of these switches: site/test-fixtures/regen-scheduler.mjs
// and site/test/scheduler.test.mjs.
//
// The lab never evaluates a property. Liveness verdicts are TLC's, read from
// the variant files (data-variants) and shown only on request.

/* ------------------------------------------------------------------ */
/* Graph arithmetic (pure; shared with the Node tests)                 */
/* ------------------------------------------------------------------ */

export const NEXT = 'Next';

/** "Acquire(A)" -> "Acquire"; "Tick" -> "Tick". */
export function familyOf(label) {
  const m = /^\s*([^(\s]+)/.exec(String(label));
  return m ? m[1] : String(label);
}

/** Action families in order of first appearance. */
export function actionFamilies(data) {
  const out = [];
  for (const e of data.edges) { const f = familyOf(e.action); if (e.action && !out.includes(f)) out.push(f); }
  return out;
}

/** Every action label that labels a real (state-changing) step, sorted by family then label. */
export function actionLabels(data) {
  const fams = actionFamilies(data);
  const labs = [...new Set(data.edges.filter((e) => e.from !== e.to && e.action).map((e) => e.action))];
  return labs.sort((a, b) => fams.indexOf(familyOf(a)) - fams.indexOf(familyOf(b)) || a.localeCompare(b));
}

/** state id -> Set of action labels enabled there (edges to a different state only). */
export function enabledSets(data) {
  const m = new Map(data.states.map((s) => [s.id, new Set()]));
  for (const e of data.edges) if (e.from !== e.to && e.action) m.get(e.from)?.add(e.action);
  return m;
}

/**
 * The fairness conditions a switch setting stands for.
 * fairness: { [family]: 'WF' | 'SF' }, with NEXT for the whole next-state relation.
 */
export function constraintsFor(data, fairness = {}) {
  const out = [];
  const labels = actionLabels(data);
  const kind = (k) => (k === 'WF' || k === 'SF' ? k : null);
  if (kind(fairness[NEXT])) out.push({ name: `${fairness[NEXT]}_vars(Next)`, kind: fairness[NEXT], action: NEXT, labels: new Set(labels) });
  for (const fam of actionFamilies(data)) {
    if (fam === NEXT || !kind(fairness[fam])) continue;
    for (const l of labels.filter((x) => familyOf(x) === fam)) out.push({ name: `${fairness[fam]}_vars(${l})`, kind: fairness[fam], action: l, labels: new Set([l]) });
  }
  return out;
}

/** Strongly connected components of the subgraph on `ids` (Tarjan, iterative). */
export function sccs(ids, succ) {
  const inSet = new Set(ids);
  const index = new Map(), low = new Map(), onStack = new Set();
  const stack = [], out = [];
  let n = 0;
  for (const root of ids) {
    if (index.has(root)) continue;
    const work = [[root, 0]];
    index.set(root, n); low.set(root, n); n++; stack.push(root); onStack.add(root);
    while (work.length) {
      const top = work[work.length - 1];
      const [v, k] = top;
      const ks = (succ.get(v) || []).filter((w) => inSet.has(w));
      if (k < ks.length) {
        top[1]++;
        const w = ks[k];
        if (!index.has(w)) { index.set(w, n); low.set(w, n); n++; stack.push(w); onStack.add(w); work.push([w, 0]); }
        else if (onStack.has(w)) low.set(v, Math.min(low.get(v), index.get(w)));
      } else {
        work.pop();
        if (work.length) { const u = work[work.length - 1][0]; low.set(u, Math.min(low.get(u), low.get(v))); }
        if (low.get(v) === index.get(v)) {
          const comp = [];
          let w;
          do { w = stack.pop(); onStack.delete(w); comp.push(w); } while (w !== v);
          out.push(comp.sort((a, b) => a - b));
        }
      }
    }
  }
  return out;
}

/**
 * The maximal sets of states that some fair behavior can visit for ever: the
 * fair components. Every state may stutter, so a single state is a cycle.
 * With `refuse` (an action label), only behaviors that take that action
 * finitely often count: its steps are left out of the cycles, but it still
 * counts as enabled wherever TLC's graph has it. That is the hostile
 * scheduler's map: where it can stay for ever without ever serving the victim.
 * A component C is unfair under WF(A) when A is enabled in every state of C and
 * no A step stays inside C. Under SF(A), when A is enabled somewhere in C and
 * no A step stays inside C: then a fair cycle in C must avoid every state where
 * A is enabled, so those states are removed and the rest is split again.
 */
export function fairComponents(data, fairness = {}, refuse = null) {
  const en = enabledSets(data);
  const cons = constraintsFor(data, fairness);
  const succ = new Map(data.states.map((s) => [s.id, []]));
  const inner = [];
  for (const e of data.edges) if (e.from !== e.to && e.action !== refuse) { succ.get(e.from).push(e.to); inner.push(e); }
  const enabledIn = (c, s) => [...c.labels].some((l) => en.get(s).has(l));
  const out = [];
  const visit = (ids) => {
    for (const comp of sccs(ids, succ)) {
      const C = new Set(comp);
      const takenIn = (c) => inner.some((e) => C.has(e.from) && C.has(e.to) && c.labels.has(e.action));
      if (cons.some((c) => c.kind === 'WF' && !takenIn(c) && comp.every((s) => enabledIn(c, s)))) continue;
      const sf = cons.find((c) => c.kind === 'SF' && !takenIn(c) && comp.some((s) => enabledIn(c, s)));
      if (sf) { visit(comp.filter((s) => !enabledIn(sf, s))); continue; }
      out.push(comp);
    }
  };
  visit(data.states.map((s) => s.id));
  return out.sort((a, b) => a[0] - b[0]);
}

/**
 * Judge one loop the learner closed. loopStates: the state ids of the loop;
 * loopSteps: the action labels of its steps (empty for a loop that stutters).
 * Returns { fair, broken: [{ c, enabledIn, of }] } for the current fairness.
 */
export function judgeLoop(data, fairness, loopStates, loopSteps) {
  const en = enabledSets(data);
  const states = [...new Set(loopStates)];
  const taken = new Set(loopSteps);
  const broken = [];
  const notes = [];
  for (const c of constraintsFor(data, fairness)) {
    const isTaken = [...c.labels].some((l) => taken.has(l));
    const k = states.filter((s) => [...c.labels].some((l) => en.get(s).has(l))).length;
    if (isTaken) continue;
    if ((c.kind === 'WF' && k === states.length) || (c.kind === 'SF' && k > 0)) broken.push({ c, enabledIn: k, of: states.length });
    else notes.push({ c, enabledIn: k, of: states.length });
  }
  return { fair: broken.length === 0, broken, notes };
}

/** Short value text for a node: functions and records as "k:v", strings unquoted. */
export function compact(v, fmt) {
  const one = (x) => (typeof x === 'string' ? x : x && typeof x === 'object' && 'mv' in x ? x.mv : typeof x === 'boolean' ? (x ? 'TRUE' : 'FALSE') : fmt(x));
  if (v && typeof v === 'object') {
    if (v.fn) return v.fn.map(([k, x]) => `${one(k)}:${one(x)}`).join(' ');
    if (v.rec) return Object.entries(v.rec).map(([k, x]) => `${k}:${one(x)}`).join(' ');
  }
  return one(v);
}

/* ------------------------------------------------------------------ */
/* View                                                                 */
/* ------------------------------------------------------------------ */

const PATTERNS = [
  { id: 'diag', words: 'diagonal hatching' },
  { id: 'dots', words: 'dots' },
  { id: 'cross', words: 'cross-hatching' },
];
const SVGNS = 'http://www.w3.org/2000/svg';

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

async function loadVariants(fig, data, BASE) {
  const urls = (fig.dataset.variants || '').split(/\s+/).filter((u) => u && u.startsWith(BASE));
  const out = [data];
  for (const u of urls.slice(1)) {
    try {
      const r = await fetch(u, { credentials: 'same-origin' });
      if (r.ok) out.push(await r.json());
    } catch { /* a missing variant only removes its verdict from the list */ }
  }
  return out;
}

export async function mount(fig, data, api) {
  await loadCss(`${api.BASE}assets/labs/scheduler.css`);
  let variants = [data];
  try { variants = await loadVariants(fig, data, api.BASE); } catch { /* base only */ }
  try { build(fig, data, variants, api); } catch {
    api.announce(fig, 'The interactive view could not start. The static view and its table are still here.');
  }
}

const sameFairness = (a = {}, b = {}) => {
  const norm = (x) => Object.entries(x).filter(([, k]) => k === 'WF' || k === 'SF').sort().map(([f, k]) => `${f}=${k}`).join(',');
  return norm(a) === norm(b);
};

function build(fig, data, variants, api) {
  const { h, announce, fmt, narrow } = api;
  const uid = fig.id || 'sched';
  const byId = new Map(data.states.map((s) => [s.id, s]));
  const en = enabledSets(data);
  const labels = actionLabels(data);
  const fams = actionFamilies(data);
  const out = new Map(data.states.map((s) => [s.id, []]));
  for (const e of data.edges) if (e.from !== e.to) out.get(e.from).push(e);
  const big = data.states.length > 40;

  /* ---------- state ---------- */
  let fairness = {};
  let path = [{ id: data.init[0], via: null }];
  let loop = null;         // index into path where the loop starts, once closed
  let backVia = null;      // label of the closing step (null: stutters for ever)
  let comps = [];
  let refuse = null;       // an action label the scheduler refuses to take for ever, or null

  /* ---------- fairness switches ---------- */
  const famRows = [NEXT, ...fams.filter((f) => f !== NEXT)];
  const famHasParams = (f) => labels.some((l) => familyOf(l) === f && l.includes('('));
  const switches = h('div', { class: 'sg-sw' });
  const radios = new Map();
  famRows.forEach((f, k) => {
    const name = `${uid}-fair-${k}`;
    const opts = f === NEXT ? ['', 'WF'] : ['', 'WF', 'SF'];
    const fs = h('fieldset', { class: 'sg-fam' }, h('legend', {}, f === NEXT ? h('span', {}, h('code', { text: 'Next' }), ' (any step)') : h('code', { text: famHasParams(f) ? `${f}(…)` : f })));
    for (const o of opts) {
      const id = `${name}-${o || 'none'}`;
      const r = h('input', { type: 'radio', name, id, value: o, checked: o === '' });
      r.addEventListener('change', () => { if (r.checked) setFair(f, o); });
      radios.set(`${f}|${o}`, r);
      fs.append(h('label', { class: 'sg-opt', for: id }, r, h('span', { text: o || 'none' })));
    }
    switches.append(fs);
  });
  function setFair(f, o, quiet) {
    if (o) fairness[f] = o; else delete fairness[f];
    if (!quiet) refresh(`${o ? `${o} on ${f === NEXT ? 'Next' : f}` : `No fairness on ${f === NEXT ? 'Next' : f}`}. ${describeComps()}`);
  }
  function setAll(fair) {
    fairness = { ...fair };
    for (const f of famRows) {
      const k = fairness[f] || '';
      const r = radios.get(`${f}|${k}`);
      if (r) r.checked = true;
    }
  }

  /* ---------- the scheduler's refusal ---------- */
  const refuseBox = h('fieldset', { class: 'sg-fam sg-refuse' }, h('legend', { text: 'Refuse one action for ever' }));
  ['', ...labels].forEach((l, k) => {
    const id = `${uid}-refuse-${k}`;
    const r = h('input', { type: 'radio', name: `${uid}-refuse`, id, value: l, checked: l === '' });
    r.addEventListener('change', () => {
      if (!r.checked) return;
      refuse = l || null;
      refresh(`${refuse ? `You refuse ${refuse} from some point on.` : 'You refuse nothing.'} ${describeComps()}`);
    });
    refuseBox.append(h('label', { class: 'sg-opt', for: id }, r, h('span', { text: l || 'nothing' })));
  });

  /* ---------- TLC's runs ---------- */
  const runs = h('ul', { class: 'sg-runs' });
  for (const v of variants) {
    const has = v.fairness && typeof v.fairness === 'object';
    const name = v.label || (v.variant === 'base' ? 'as in the lesson' : v.variant);
    const useB = h('button', { type: 'button', class: 'btn', text: 'Use these rules', disabled: !has });
    const showB = h('button', { type: 'button', class: 'btn', text: 'Show TLC’s verdict', 'aria-expanded': 'false' });
    const vd = h('div', { class: 'sg-vd', hidden: true });
    const words = !v.verdict ? 'no verdict recorded' : (v.verdict.kind === 'pass' || (v.verdict.holds && !v.verdict.name)) ? 'TLC found no violation' : `${v.verdict.name || v.verdict.kind} ${v.verdict.holds ? 'holds' : 'violated'}`;
    vd.append(h('p', { class: `verdict ${v.verdict?.holds ? 'holds' : 'violated'}` }, h('span', { class: 'g', 'aria-hidden': 'true', text: v.verdict?.holds ? '✓' : '✗' }), words, v.loopTo !== undefined ? ' · loop' : ''));
    if (Array.isArray(v.trace) && v.trace.length && v.loopTo !== undefined) {
      const replay = h('button', { type: 'button', class: 'btn', text: 'Replay TLC’s lasso' });
      replay.addEventListener('click', () => replayTlc(v, name));
      vd.append(replay);
    }
    showB.addEventListener('click', () => {
      const open = vd.hidden;
      vd.hidden = !open;
      showB.setAttribute('aria-expanded', open ? 'true' : 'false');
      showB.textContent = open ? 'Hide TLC’s verdict' : 'Show TLC’s verdict';
      if (open) announce(fig, `TLC, ${name}: ${words}.`);
    });
    useB.addEventListener('click', () => { setAll(v.fairness); refresh(`Rules of TLC’s run “${name}”. ${describeComps()}`); });
    runs.append(h('li', { class: 'sg-run', 'data-variant': v.variant || '' },
      h('span', { class: 'sg-rn' }, h('strong', { text: name }), has ? h('span', { class: 'muted small', text: ` · ${fairText(v.fairness)}` }) : h('span', { class: 'muted small', text: ' · its fairness is not recorded in the lab data' })),
      h('span', { class: 'sg-rb' }, useB, showB), vd));
  }
  function fairText(f) {
    const parts = Object.entries(f || {}).filter(([, k]) => k === 'WF' || k === 'SF').map(([fam, k]) => `${k} on ${fam === NEXT ? 'Next' : famHasParams(fam) ? `each ${fam}` : fam}`);
    return parts.length ? parts.join(', ') : 'no fairness';
  }

  /* ---------- graph ---------- */
  const graphBox = h('div', { class: 'sg-graph' });
  const graphToggle = h('button', { type: 'button', class: 'btn', 'aria-expanded': 'true', text: 'Hide the graph' });
  let svg = null;
  const nodeEls = new Map();
  const edgeEls = [];
  function drawGraph() {
    const depth = new Map();
    const q = [];
    for (const id of data.init) { depth.set(id, 0); q.push(id); }
    while (q.length) { const id = q.shift(); for (const e of out.get(id)) if (!depth.has(e.to)) { depth.set(e.to, depth.get(id) + 1); q.push(e.to); } }
    const layers = [];
    for (const s of data.states) (layers[depth.get(s.id) ?? 0] ||= []).push(s.id);
    const W = 170, H = 22 + 15 * data.vars.length, GX = 22, GY = 44, PAD = 14;
    const widest = Math.max(...layers.map((l) => l.length));
    const width = PAD * 2 + widest * W + (widest - 1) * GX;
    const height = PAD * 2 + layers.length * H + (layers.length - 1) * GY;
    const pos = new Map();
    layers.forEach((ids, r) => {
      const x0 = (width - (ids.length * W + (ids.length - 1) * GX)) / 2;
      ids.forEach((id, k) => pos.set(id, { x: x0 + k * (W + GX), y: PAD + r * (H + GY) }));
    });
    const s = (tag, attrs = {}, ...kids) => { const el = document.createElementNS(SVGNS, tag); for (const [k, v] of Object.entries(attrs)) el.setAttribute(k, v); el.append(...kids); return el; };
    svg = s('svg', { class: 'sg-svg', viewBox: `0 0 ${width} ${height}`, role: 'img', 'aria-labelledby': `${uid}-gt`, preserveAspectRatio: 'xMidYMin meet' });
    svg.append(s('title', { id: `${uid}-gt` }, `TLC's state graph, ${data.states.length} states. Fair components are hatched; your path is drawn bold. The list of components below says the same in words.`));
    const defs = s('defs');
    defs.append(s('marker', { id: `${uid}-ah`, viewBox: '0 0 10 10', refX: '9', refY: '5', markerWidth: '7', markerHeight: '7', orient: 'auto-start-reverse' }, s('path', { class: 'sg-ah', d: 'M0,0 L10,5 L0,10 z' })));
    defs.append(s('pattern', { id: `${uid}-p-diag`, patternUnits: 'userSpaceOnUse', width: '7', height: '7', patternTransform: 'rotate(45)' }, s('rect', { class: 'sg-pbg', width: '7', height: '7' }), s('line', { class: 'sg-hatch', x1: '0', y1: '0', x2: '0', y2: '7' })));
    defs.append(s('pattern', { id: `${uid}-p-dots`, patternUnits: 'userSpaceOnUse', width: '7', height: '7' }, s('rect', { class: 'sg-pbg', width: '7', height: '7' }), s('circle', { class: 'sg-dot', cx: '3.5', cy: '3.5', r: '1.4' })));
    defs.append(s('pattern', { id: `${uid}-p-cross`, patternUnits: 'userSpaceOnUse', width: '8', height: '8' }, s('rect', { class: 'sg-pbg', width: '8', height: '8' }), s('path', { class: 'sg-hatch', d: 'M0,0 L8,8 M8,0 L0,8' })));
    svg.append(defs);
    const drawn = new Set();
    for (const e of data.edges) {
      if (e.from === e.to) continue;
      const k = `${e.from}>${e.to}`;
      if (drawn.has(k)) continue;
      drawn.add(k);
      const a = pos.get(e.from), b = pos.get(e.to);
      const x1 = a.x + W / 2, x2 = b.x + W / 2;
      let d;
      if (b.y > a.y) d = `M${x1},${a.y + H} L${x2},${b.y - 2}`;
      else {
        const off = b.y === a.y ? -30 : 30 + Math.abs(a.x - b.x) / 6;
        const side = x2 >= x1 ? 1 : -1;
        d = `M${a.x + (side > 0 ? W : 0)},${a.y + H / 2} C${a.x + (side > 0 ? W + off : -off)},${a.y + H / 2} ${b.x + (side > 0 ? W + off : -off)},${b.y + H / 2} ${b.x + (side > 0 ? W : 0)},${b.y + H / 2 + 2}`;
      }
      const p = s('path', { class: 'sg-e', d, 'marker-end': `url(#${uid}-ah)` });
      edgeEls.push({ from: e.from, to: e.to, el: p });
      svg.append(p);
    }
    for (const st of data.states) {
      const p = pos.get(st.id);
      const rect = s('rect', { class: 'sg-box', x: String(p.x), y: String(p.y), width: String(W), height: String(H), rx: '6' });
      const shade = s('rect', { class: 'sg-shade', x: String(p.x), y: String(p.y), width: String(W), height: String(H), rx: '6', fill: 'none' });
      const t = s('text', { x: String(p.x + 8), y: String(p.y + 15) });
      t.append(s('tspan', { class: 'sg-id' }, `${st.id}`));
      t.append(s('tspan', { class: 'sg-mark', dx: '6' }, ''));
      data.vars.forEach((v, i) => {
        const txt = `${v} ${compact(st.v[v], fmt)}`;
        t.append(s('tspan', { x: String(p.x + 8), y: String(p.y + 30 + 15 * i), class: 'sg-val' }, txt.length > 25 ? `${txt.slice(0, 24)}…` : txt));
      });
      const g = s('g', { class: `sg-n${data.init.includes(st.id) ? ' init' : ''}` }, rect, shade, t);
      g.addEventListener('click', () => {
        const cur = path[path.length - 1].id;
        const es = out.get(cur).filter((e) => e.to === st.id);
        if (loop === null && es.length === 1) step(es[0]);
      });
      nodeEls.set(st.id, { g, shade, mark: t.childNodes[1] });
      svg.append(g);
    }
    graphBox.replaceChildren(svg);
  }
  graphToggle.addEventListener('click', () => {
    const open = graphBox.hidden;
    graphBox.hidden = !open;
    graphToggle.setAttribute('aria-expanded', open ? 'true' : 'false');
    graphToggle.textContent = open ? 'Hide the graph' : 'Show the graph';
    if (open && !svg) { drawGraph(); paintGraph(); }
  });

  /* ---------- play ---------- */
  const nowCard = h('div', { class: 'sg-now' });
  const stepsBox = h('div', { class: 'sg-steps', role: 'group', 'aria-label': 'Steps you can take from here. Arrow keys move between them, Home and End jump to the ends, slash finds a step.' });
  const findIn = h('input', { type: 'search', class: 'num-in sg-find', id: `${uid}-find`, placeholder: labels[0] || 'Next', autocomplete: 'off', spellcheck: 'false', 'aria-keyshortcuts': '/', 'aria-describedby': `${uid}-findn` });
  const findN = h('span', { class: 'small muted', id: `${uid}-findn` });
  const findRow = h('p', { class: 'sg-findr' }, h('label', { class: 'lbl', for: findIn.id, text: 'Find a step' }), findIn, findN);
  let shownAt = null;      // the state whose steps the list shows; a new state clears Find
  const undoB = h('button', { type: 'button', class: 'btn', text: 'Undo' });
  const restartB = h('button', { type: 'button', class: 'btn', text: 'Start over' });
  const judgeBox = h('div', { class: 'sg-judge', 'aria-live': 'polite' });
  const compList = h('ul', { class: 'sg-comps' });
  const tlHead = h('tr');
  const tlBody = h('tbody');
  const timeline = h('table', { class: 'sg-tl' }, h('caption', { text: 'Your path. A shaded cell means the action is enabled in that state; ✓ marks the step you took from it.' }), h('thead', {}, tlHead), tlBody);

  const stateLine = (id) => data.vars.map((v) => `${v} = ${fmt(byId.get(id).v[v])}`).join(', ');
  const short = (id) => data.vars.map((v) => `${v} ${compact(byId.get(id).v[v], fmt)}`).join(' · ');

  function step(e) {
    if (loop !== null) return;
    path.push({ id: e.to, via: e.action });
    const first = path.findIndex((p) => p.id === e.to);
    refresh(`${e.action}. Now in state ${e.to}: ${stateLine(e.to)}.${first < path.length - 1 ? ` You have been here before, at step ${first + 1}. You can close the loop.` : ''}`);
    focusFirstStep();
  }
  function closeLoop(at) {
    // The last path entry repeats path[at]; drop it and remember the closing step.
    backVia = path[path.length - 1].via;
    path.pop();
    loop = at;
    const v = verdictNow();
    refresh(`Loop closed: states ${path.slice(loop).map((p) => p.id).join(', ')} repeat for ever. ${v.fair ? 'These rules allow this behavior.' : `Ruled out by ${v.broken.map((b) => b.c.name).join(' and ')}.`}`);
    judgeBox.focus();
  }
  function stutter() {
    loop = path.length - 1;
    backVia = null;
    const v = verdictNow();
    refresh(`You stop: state ${path[loop].id} repeats for ever. ${v.fair ? 'These rules allow this behavior.' : `Ruled out by ${v.broken.map((b) => b.c.name).join(' and ')}.`}`);
    judgeBox.focus();
  }
  function verdictNow() {
    const ls = path.slice(loop).map((p) => p.id);
    const steps = path.slice(loop + 1).map((p) => p.via);
    if (backVia) steps.push(backVia);
    return judgeLoop(data, fairness, ls, steps);
  }
  function replayTlc(v, name) {
    const ids = v.trace.filter((id) => byId.has(id));
    if (!ids.length) return;
    if (v.fairness) setAll(v.fairness);
    path = ids.map((id, k) => ({ id, via: k ? (data.edges.find((e) => e.from === ids[k - 1] && e.to === id)?.action || '') : null }));
    if (v.loopTo === ids[ids.length - 1]) { loop = ids.length - 1; backVia = null; }
    else {
      const at = ids.indexOf(v.loopTo);
      loop = at < 0 ? ids.length - 1 : at;
      backVia = at < 0 ? null : (data.edges.find((e) => e.from === ids[ids.length - 1] && e.to === v.loopTo)?.action || '');
    }
    refresh(`TLC’s lasso for “${name}”: ${ids.length} states, then ${backVia ? `back to state ${v.loopTo}` : `state ${ids[ids.length - 1]} repeats for ever`}. ${verdictNow().fair ? 'These rules allow it.' : 'These rules rule it out.'}`);
  }
  undoB.addEventListener('click', () => {
    if (loop !== null) { if (backVia) path.push({ id: path[loop].id, via: backVia }); loop = null; backVia = null; refresh('Loop opened again.'); return; }
    if (path.length > 1) { path.pop(); refresh(`Back in state ${path[path.length - 1].id}.`); }
    focusFirstStep();
  });
  restartB.addEventListener('click', () => { path = [{ id: data.init[0], via: null }]; loop = null; backVia = null; refresh(`Start over in state ${data.init[0]}.`); focusFirstStep(); });
  function focusFirstStep() { const b = [...stepsBox.querySelectorAll('button')].find((x) => !x.disabled && !x.hidden); if (b) b.focus(); }

  /* ---------- find a step, and arrow keys over the list (AUTHORING §9.6) ---------- */
  // Find narrows the action steps by their text (action, target state, values). "Close the loop"
  // and "Stop here" are not steps out of the state, so they always stay in the list.
  function filterSteps(speak) {
    const q = findIn.value.trim().toLowerCase().replace(/\s+/g, ' ');
    const all = [...stepsBox.querySelectorAll('.sg-step')];
    let n = 0;
    for (const b of all) { const hit = !q || b.textContent.toLowerCase().replace(/\s+/g, ' ').includes(q); b.hidden = !hit; if (hit) n++; }
    findN.textContent = q ? `${n} of ${all.length} ${all.length === 1 ? 'step matches' : 'steps match'}` : '';
    const usable = [...stepsBox.querySelectorAll('button')].filter((x) => !x.hidden && !x.disabled);
    stepsBox.querySelectorAll('button').forEach((x) => { x.tabIndex = x === usable[0] ? 0 : -1; });
    if (speak) announce(fig, q ? `${findN.textContent}.${n ? ' Enter or Down arrow goes to the first.' : ''}` : 'Find cleared. Every step is listed.');
  }
  findIn.addEventListener('input', () => filterSteps(true));
  findIn.addEventListener('keydown', (e) => {
    if (e.key === 'Enter' || e.key === 'ArrowDown') { e.preventDefault(); focusFirstStep(); }
    if (e.key === 'Escape' && findIn.value) { e.preventDefault(); findIn.value = ''; filterSteps(true); }
  });
  api.slash(fig, () => (loop !== null ? 'The loop is closed, so there are no steps to find. Undo opens it again.' : findIn));

  function renderNow() {
    const cur = path[path.length - 1].id;
    const enabled = labels.filter((l) => en.get(cur).has(l));
    if (shownAt !== cur || loop !== null) { findIn.value = ''; shownAt = loop !== null ? null : cur; }
    findRow.hidden = loop !== null;
    nowCard.replaceChildren(
      h('p', { class: 'lbl', text: loop === null ? `Now · state ${cur} · step ${path.length}` : 'Your lasso is closed' }),
      h('p', { class: 'sg-vals', text: stateLine(cur) }),
      h('p', { class: 'small' }, h('span', { class: 'muted', text: 'Enabled here: ' }), enabled.length ? enabled.join(', ') : 'nothing (only stuttering)'));
    stepsBox.replaceChildren();
    if (loop !== null) {
      stepsBox.append(h('p', { class: 'small', text: 'Undo to open the loop again, change the fairness switches, or start over.' }));
      return;
    }
    const first = path.findIndex((p) => p.id === cur);
    if (first < path.length - 1) {
      const c = h('button', { type: 'button', class: 'btn primary', text: `Close the loop: back to step ${first + 1}, for ever` });
      c.addEventListener('click', () => closeLoop(first));
      stepsBox.append(c);
    }
    for (const e of out.get(cur)) {
      const b = h('button', { type: 'button', class: 'btn sg-step' }, h('span', { class: 'sg-a', text: e.action }), h('span', { 'aria-hidden': 'true', text: ' → ' }), h('span', { class: 'vh', text: ' leads to ' }), `state ${e.to}: ${short(e.to)}`);
      b.addEventListener('click', () => step(e));
      stepsBox.append(b);
    }
    const st = h('button', { type: 'button', class: 'btn sg-stop', text: 'Stop here: stutter for ever' });
    st.addEventListener('click', stutter);
    stepsBox.append(st);
    api.rove([...stepsBox.querySelectorAll('button')]);
    filterSteps(false);
  }

  function renderJudge() {
    judgeBox.replaceChildren();
    judgeBox.tabIndex = -1;
    if (loop === null) {
      judgeBox.append(h('p', { class: 'muted small', text: 'Close a loop (step back into a state you have visited) or stop, and the lab says whether the fairness rules allow that behavior.' }));
      return;
    }
    const v = verdictNow();
    const ls = path.slice(loop).map((p) => p.id);
    const tlcRun = variants.find((x) => x.fairness && sameFairness(x.fairness, fairness));
    judgeBox.append(h('p', { class: `verdict ${v.fair ? 'holds' : 'violated'}` }, h('span', { class: 'g', 'aria-hidden': 'true', text: v.fair ? '✓' : '✗' }),
      v.fair ? 'allowed: a behavior these rules count' : 'ruled out by these rules'));
    judgeBox.append(h('p', { text: backVia ? `Loop: states ${ls.join(' → ')} → back to ${ls[0]}, for ever.` : `Stop: state ${ls[0]} repeats for ever (stuttering).` }));
    const ul = h('ul', { class: 'sg-why' });
    for (const b of v.broken) {
      ul.append(h('li', {}, h('span', { class: 'g', 'aria-hidden': 'true', text: '✗ ' }), h('code', { text: b.c.name }), b.c.kind === 'WF'
        ? `: ${b.c.action === NEXT ? 'some step' : b.c.action} is enabled in every state of the loop (${b.of} of ${b.of}) and never taken.`
        : `: ${b.c.action === NEXT ? 'some step' : b.c.action} is enabled in ${b.enabledIn} of the ${b.of} loop states and never taken.`));
    }
    for (const n of v.notes) {
      ul.append(h('li', { class: 'muted' }, h('span', { 'aria-hidden': 'true', text: '· ' }), h('code', { text: n.c.name }), n.enabledIn === 0
        ? `: ${n.c.action === NEXT ? 'no step' : n.c.action} is never enabled in the loop, so it asks for nothing.`
        : `: ${n.c.action} is enabled in ${n.enabledIn} of the ${n.of} loop states, not all, and never taken. Weak fairness asks for nothing here.`));
    }
    if (!constraintsFor(data, fairness).length) ul.append(h('li', { class: 'muted', text: 'No fairness is switched on, so every loop and every stop is a behavior the spec allows.' }));
    judgeBox.append(ul);
    if (tlcRun) judgeBox.append(h('p', { class: 'small muted', text: `These switches are the fairness of TLC’s run “${tlcRun.label || tlcRun.variant}”. Its verdict is in the list above.` }));
  }

  function describeComps() {
    const how = refuse ? `without ever taking ${refuse} again` : '';
    if (!comps.length) return `No behavior these rules allow can stay anywhere for ever ${how}: the scheduler must take ${refuse} again and again.`;
    return `A behavior these rules allow can stay for ever${how ? ` ${how}` : ''} in ${comps.length === 1 ? 'one component' : `${comps.length} components`}: ${comps.map((c) => `states ${c.join(', ')}`).join('; ')}.`;
  }
  function renderComps() {
    compList.replaceChildren(...comps.map((c, k) => h('li', {},
      h('span', { class: `sg-sw-${PATTERNS[k % PATTERNS.length].id}`, 'aria-hidden': 'true' }),
      `Component ${k + 1} (${PATTERNS[k % PATTERNS.length].words}): state${c.length > 1 ? 's' : ''} ${c.join(', ')}${c.length === 1 ? ', stuttering for ever' : ''}.`)));
    if (!comps.length) compList.append(h('li', { text: `None. Every behavior these rules allow takes ${refuse} infinitely often.` }));
    const rest = data.states.length - comps.reduce((a, c) => a + c.length, 0);
    if (rest && comps.length) compList.append(h('li', { class: 'muted', text: `The other ${rest} state${rest === 1 ? ' is' : 's are'} passed through only finitely often by any such behavior.` }));
  }

  function paintGraph() {
    if (!svg) return;
    const onPath = new Set(path.map((p) => p.id));
    const cur = path[path.length - 1].id;
    const compOf = new Map();
    comps.forEach((c, k) => c.forEach((id) => compOf.set(id, k)));
    for (const [id, n] of nodeEls) {
      const k = compOf.get(id);
      n.shade.setAttribute('fill', k === undefined ? 'none' : `url(#${uid}-p-${PATTERNS[k % PATTERNS.length].id})`);
      n.g.classList.toggle('fair', k !== undefined);
      n.g.classList.toggle('on', onPath.has(id));
      n.g.classList.toggle('cur', id === cur && loop === null);
      n.g.classList.toggle('in-loop', loop !== null && path.slice(loop).some((p) => p.id === id));
      n.mark.textContent = id === cur && loop === null ? '◉ now' : (loop !== null && path[loop].id === id ? '↩ loop' : '');
    }
    const used = new Set();
    path.forEach((p, k) => { if (k) used.add(`${path[k - 1].id}>${p.id}`); });
    if (loop !== null && backVia) used.add(`${path[path.length - 1].id}>${path[loop].id}`);
    for (const e of edgeEls) e.el.classList.toggle('on', used.has(`${e.from}>${e.to}`));
  }

  function renderTimeline() {
    const cols = path.map((p, k) => ({ ...p, k }));
    tlHead.replaceChildren(h('th', { scope: 'col', text: 'Step' }),
      ...cols.map((c) => h('th', { scope: 'col', class: loop !== null && c.k >= loop ? 'in-loop' : '' }, h('span', { text: String(c.k + 1) }), h('span', { class: 'sg-sid', text: `s${c.id}` }))),
      ...(loop !== null ? [h('th', { scope: 'col', class: 'in-loop' }, h('span', { 'aria-hidden': 'true', text: '↩' }), h('span', { class: 'vh', text: 'loop' }))] : []));
    const rows = [];
    for (const v of data.vars) {
      rows.push(h('tr', { class: 'sg-var' }, h('th', { scope: 'row' }, h('code', { text: v })),
        ...cols.map((c) => h('td', { class: loop !== null && c.k >= loop ? 'in-loop' : '', text: compact(byId.get(c.id).v[v], fmt) })),
        loop !== null ? h('td', { class: 'in-loop', text: backVia ? `back to step ${loop + 1}` : 'for ever' }) : null));
    }
    const nextLabel = (k) => (k + 1 < path.length ? path[k + 1].via : (loop !== null && k === path.length - 1 ? backVia : null));
    for (const l of labels) {
      rows.push(h('tr', {}, h('th', { scope: 'row' }, h('code', { text: l })),
        ...cols.map((c) => {
          const on = en.get(c.id).has(l);
          const took = nextLabel(c.k) === l;
          return h('td', { class: `${on ? 'en' : 'off'}${loop !== null && c.k >= loop ? ' in-loop' : ''}${took ? ' took' : ''}` },
            h('span', { 'aria-hidden': 'true', text: took ? '✓' : on ? '▮' : '' }), h('span', { class: 'vh', text: took ? 'taken' : on ? 'enabled' : 'not enabled' }));
        }),
        loop !== null ? h('td', { class: 'in-loop' }) : null));
    }
    tlBody.replaceChildren(...rows);
  }

  function refresh(msg) {
    comps = fairComponents(data, fairness, refuse);
    renderNow();
    renderJudge();
    renderComps();
    renderTimeline();
    paintGraph();
    for (const li of runs.children) {
      const v = variants.find((x) => (x.variant || '') === li.dataset.variant);
      li.classList.toggle('match', !!(v && v.fairness && sameFairness(v.fairness, fairness)));
    }
    if (msg) announce(fig, msg);
  }

  /* ---------- assemble ---------- */
  const live = h('div', { class: 'lab-live sg' },
    h('h3', { class: 'sg-h', text: 'Fairness rules' }),
    h('p', { class: 'small muted', text: 'Switch fairness on per action. WF: an action enabled in every state from some point on must be taken. SF: an action enabled again and again must be taken. Enabled means the state has a step with that action to a different state in TLC’s graph.' }),
    switches,
    h('details', { class: 'sg-tlc' }, h('summary', { text: 'TLC’s runs, one per fairness assumption' }), runs),
    h('div', { class: 'sg-play' },
      h('div', { class: 'sg-left' }, h('div', { class: 'lab-ctl' }, graphToggle), graphBox,
        h('h3', { class: 'sg-h', text: 'Fair components' }),
        h('p', { class: 'small muted', text: 'Hatched: where a behavior these rules allow can stay for ever. Pick an action to refuse, and the hatching shows where you can stay for ever without taking it again.' }),
        refuseBox, compList),
      h('div', { class: 'sg-right' }, h('h3', { class: 'sg-h', text: 'You are the scheduler' }), nowCard, findRow, stepsBox, h('p', { class: 'tt-row' }, undoB, restartB), judgeBox)),
    h('h3', { class: 'sg-h', text: 'Timeline: enabled bands along your path' }),
    h('div', { class: 'sg-scroll' }, timeline));

  if (big || narrow()) { graphBox.hidden = true; graphToggle.setAttribute('aria-expanded', 'false'); graphToggle.textContent = 'Show the graph'; } else drawGraph();
  refresh();
  fig.querySelector('.lab-static').replaceWith(live);
  announce(fig, `You are the scheduler, in state ${data.init[0]}. Choose each step from the list: arrow keys move between steps, and / finds one. ${describeComps()}`);
}
