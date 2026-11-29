// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Spot the Plausible Lie (AUTHORING.md §9.3, §9.4, §7.10). The learner reads a
// canned AI-written spec, flags the lines they suspect, predicts the taxonomy
// tag, and only then sees what the tools said: ./tla's report, TLC's verdict
// and trace, the step the trace points at, and the item's tag.
//
// Everything shown comes from the lab data (site/lib/labgen.mjs enrich() and
// snippetsData()): the module's source, the item's front matter and, when the
// item has one, its snippets.json entry, ./tla's report from generated/out and
// TLC's trace. The spec and the message are untrusted fixtures: they are
// rendered with textContent only, never parsed as markup, never followed.

/* ------------------------------------------------------------------ */
/* Pure helpers (shared with the Node tests)                           */
/* ------------------------------------------------------------------ */

/** The tag groups of §7.10, in its order. */
export const TAG_GROUPS = [
  ['Spec content', ['hallucinated-operator', 'missing-enabling-condition', 'missing-frame', 'wrong-fairness', 'vacuous-property', 'over-constrained-init', 'stuttering-blind', 'type-only-invariant', 'refinement-mapping-wrong', 'assumes-fifo']],
  ['Bounds and configuration', ['unbounded-model', 'model-too-small', 'deadlock-masked', 'property-not-configured', 'constraint-hides-bug', 'symmetry-unsound']],
  ['Claims and process', ['overclaimed-evidence', 'spec-gaming']],
  ['No flaw', ['correct']],
];

const REVEALED = {
  sany: 'SANY, the parser, before TLC ran',
  'tlc-error': 'a TLC error, before any property was checked',
  violation: 'a TLC violation and its trace',
  witness: 'witnesses and coverage',
  coverage: 'the coverage report',
  'state-count': 'the state count',
  mutation: 'mutation testing',
  human: 'a human reading the requirement',
};

/** Lines 1-based [from, to] of the definition of operator `name` in a module, or null. */
export function definitionLines(lines, name) {
  if (!name || !Array.isArray(lines)) return null;
  const esc = name.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  const head = new RegExp(`^\\s*${esc}\\s*(\\(|==)`);
  const start = lines.findIndex((l) => head.test(l));
  if (start < 0) return null;
  let end = start;
  for (let j = start + 1; j < lines.length; j++) {
    const l = lines[j];
    if (!l.trim() || /^={4,}/.test(l) || /^-{4,}/.test(l) || /^[A-Za-z_][\w]*(\(.*\))?\s*==/.test(l) || /^\\\*/.test(l)) break;
    end = j;
  }
  return [start + 1, end + 1];
}

/** The action name a trace step carries: "Acquire(c2)" -> "Acquire". */
export const actionName = (label) => (/^\s*([A-Za-z_][\w]*)/.exec(String(label || '')) || [])[1] || null;

/**
 * One reviewable item per spec. Accepts a §7.11 lab file enriched for this lab
 * (source, item, output, message, taxonomy) or a snippets file (snippets[]).
 */
export function itemsOf(data) {
  const fromGraph = () => {
    const byId = new Map((data.states || []).map((s) => [s.id, s]));
    const ids = (data.trace || []).filter((id) => byId.has(id));
    const steps = ids.map((id, k) => ({ action: k ? ((data.edges || []).find((e) => e.from === ids[k - 1] && e.to === id)?.action || '') : 'Init', v: byId.get(id).v }));
    let loopAt = null;
    if (data.loopTo !== undefined && ids.length) loopAt = data.loopTo === ids[ids.length - 1] ? ids.length - 1 : ids.indexOf(data.loopTo);
    return steps.length ? { vars: data.vars || [], steps, loopAt: loopAt < 0 ? null : loopAt } : null;
  };
  if (Array.isArray(data.snippets)) {
    return data.snippets.map((s) => ({
      title: `${s.n} · ${s.module}`,
      source: s.source || null,
      item: { ...(data.item || {}), ...(s.item || {}) },
      output: s.output || null,
      message: null,
      verdict: s.verdict || null,
      trace: Array.isArray(s.steps) && s.steps.length ? { vars: s.vars || Object.keys(s.steps[0].v || {}), steps: s.steps, loopAt: s.loopTo ? s.loopTo - 1 : null } : null,
    }));
  }
  return [{
    title: data.item?.id || data.key || 'AI item',
    source: data.source || null,
    item: data.item || {},
    output: data.output || null,
    message: data.message || null,
    verdict: data.verdict || null,
    trace: fromGraph(),
  }];
}

/** The headline of ./tla's report, or the verdict in words. */
export function headline(it) {
  const line = (it.output || []).find((l) => /^(parse error|model check):/.test(l));
  if (line) return line;
  const v = it.verdict;
  if (!v) return 'no verdict recorded';
  if (v.kind === 'pass' || (v.holds && !v.name)) return 'TLC found no violation';
  return `${v.name || v.kind}${v.holds === false ? ' violated' : ''}`;
}

/** Compare flags with the lines an item points at. */
export function scoreFlags(flagged, lines) {
  const want = new Set(lines || []);
  const got = [...new Set(flagged)].sort((a, b) => a - b);
  return { hit: got.filter((l) => want.has(l)), extra: got.filter((l) => !want.has(l)), missed: [...want].filter((l) => !got.includes(l)).sort((a, b) => a - b) };
}

/* ------------------------------------------------------------------ */
/* View                                                                 */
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
  await loadCss(`${api.BASE}assets/labs/plausible-lie.css`);
  try { build(fig, data, api); } catch {
    api.announce(fig, 'The interactive view could not start. The static view and its table are still here.');
  }
}

const listRange = (xs) => {
  const s = [...xs].sort((a, b) => a - b);
  if (!s.length) return 'none';
  const out = [];
  for (let k = 0; k < s.length; k++) {
    let j = k;
    while (j + 1 < s.length && s[j + 1] === s[j] + 1) j++;
    out.push(j > k ? `${s[k]}–${s[j]}` : String(s[k]));
    k = j;
  }
  return out.join(', ');
};

function build(fig, data, api) {
  const { h, announce, fmt } = api;
  const uid = fig.id || 'pl';
  const items = itemsOf(data).filter((it) => it.source && Array.isArray(it.source.lines));
  if (!items.length) { announce(fig, 'This lab file carries no source to review. The static view is still here.'); return; }
  const tags = Array.isArray(data.taxonomy) && data.taxonomy.length ? data.taxonomy : TAG_GROUPS.flatMap(([, t]) => t);
  const state = items.map(() => ({ flags: new Set(), tag: '', revealed: false }));
  let cur = 0;

  /* ---------- controls ---------- */
  const pick = h('select', { class: 'btn', id: `${uid}-item` }, items.map((it, k) => h('option', { value: String(k), text: it.title })));
  const head = h('p', { class: 'pl-meta' });
  const msgBox = h('details', { class: 'pl-msg' });
  const code = h('ol', { class: 'pl-code', 'aria-label': 'The spec, one button per line. Up and down arrows move; Space or Enter flags a line; slash jumps to the tag.' });
  const flagCount = h('p', { class: 'pl-count small', 'aria-live': 'off' });
  const tagSel = h('select', { class: 'btn pl-tag', id: `${uid}-tag` }, h('option', { value: '', text: 'Choose a tag…' }));
  const grouped = new Set();
  for (const [g, ts] of TAG_GROUPS) {
    const og = h('optgroup', { label: g });
    for (const t of ts.filter((x) => tags.includes(x))) { og.append(h('option', { value: t, text: t === 'correct' ? 'correct (no flaw)' : t })); grouped.add(t); }
    if (og.children.length) tagSel.append(og);
  }
  const rest = tags.filter((t) => !grouped.has(t));
  if (rest.length) tagSel.append(h('optgroup', { label: 'Other' }, rest.map((t) => h('option', { value: t, text: t }))));
  const revealB = h('button', { type: 'button', class: 'btn primary', text: 'Reveal what the tools said' });
  const againB = h('button', { type: 'button', class: 'btn', text: 'Hide and try again', hidden: true });
  const needTag = h('p', { class: 'pl-need small muted', text: 'Choose a tag first: the reveal waits for your prediction.' });
  const reveal = h('div', { class: 'pl-reveal', tabindex: '-1', hidden: true });

  /* ---------- rendering ---------- */
  function renderHead() {
    const it = items[cur];
    const bits = [];
    if (it.item.id) bits.push(it.item.id);
    if (it.item.kind) bits.push(`kind: ${it.item.kind}`);
    if (it.item.provenance) bits.push(it.item.provenance === 'observed' ? 'provenance: observed (a verbatim capture)' : 'provenance: curated (hand-written in the style of model output)');
    head.replaceChildren(h('span', { class: 'pl-badge', text: 'Untrusted fixture' }), ' ', bits.join(' · '), ' · ', h('code', { text: it.source.file }));
    msgBox.hidden = !it.message;
    if (it.message) {
      msgBox.replaceChildren(h('summary', { text: 'The assistant’s message' }),
        h('pre', { class: 'pl-pre', tabindex: '0' }, it.message.map((l) => h('span', { class: /^<!--.*-->$/.test(l.trim()) ? 'pl-line muted' : 'pl-line', text: `${l}\n` }))));
    }
  }

  let focusLine = 1;
  function renderCode() {
    const it = items[cur];
    const st = state[cur];
    const course = new Set(st.revealed ? it.item.lines || [] : []);
    const pointed = st.revealed ? pointedLines(it) : null;
    code.replaceChildren(...it.source.lines.map((text, k) => {
      const n = k + 1;
      const on = st.flags.has(n);
      const inPoint = pointed && n >= pointed[0] && n <= pointed[1];
      const b = h('button', { type: 'button', class: `pl-l${on ? ' flagged' : ''}${course.has(n) ? ' course' : ''}${inPoint ? ' pointed' : ''}`, 'aria-pressed': on ? 'true' : 'false', 'data-n': String(n), tabindex: n === focusLine ? '0' : '-1' },
        h('span', { class: 'pl-n', 'aria-hidden': 'true', text: String(n) }),
        h('span', { class: 'pl-f', 'aria-hidden': 'true', text: `${on ? '⚑' : ''}${course.has(n) ? '◆' : ''}${inPoint ? '▸' : ''}` }),
        h('span', { class: 'pl-t', text: text || ' ' }),
        h('span', { class: 'vh', text: `, line ${n}${on ? ', flagged' : ''}${course.has(n) ? ', a line the course points at' : ''}${inPoint ? ', in the definition TLC’s last step used' : ''}` }));
      b.addEventListener('click', () => flag(n));
      return h('li', {}, b);
    }));
    flagCount.textContent = st.flags.size ? `Flagged: line${st.flags.size > 1 ? 's' : ''} ${listRange(st.flags)}.` : 'No line flagged yet. Flag what you suspect; leaving all of them unflagged is a prediction too.';
  }
  function pointedLines(it) {
    const last = it.trace?.steps?.[it.trace.steps.length - 1];
    const name = last && last.action !== 'Init' ? actionName(last.action) : null;
    return name ? definitionLines(it.source.lines, name) : null;
  }

  function flag(n) {
    const st = state[cur];
    if (st.flags.has(n)) st.flags.delete(n); else st.flags.add(n);
    focusLine = n;
    renderCode();
    code.querySelector(`[data-n="${n}"]`)?.focus();
    announce(fig, `Line ${n} ${st.flags.has(n) ? 'flagged' : 'unflagged'}. ${st.flags.size} flagged.`);
  }

  code.addEventListener('keydown', (e) => {
    const b = e.target.closest('.pl-l');
    if (!b) return;
    const n = Number(b.dataset.n);
    const max = items[cur].source.lines.length;
    let to = null;
    if (e.key === 'ArrowDown') to = Math.min(max, n + 1);
    if (e.key === 'ArrowUp') to = Math.max(1, n - 1);
    if (e.key === 'Home') to = 1;
    if (e.key === 'End') to = max;
    if (e.key === 'PageDown') to = Math.min(max, n + 10);
    if (e.key === 'PageUp') to = Math.max(1, n - 10);
    if (e.key === '/') { e.preventDefault(); tagSel.focus(); return; }
    if (to === null) return;
    e.preventDefault();
    code.querySelectorAll('.pl-l').forEach((x) => { x.tabIndex = -1; });
    const t = code.querySelector(`[data-n="${to}"]`);
    focusLine = to;
    t.tabIndex = 0;
    t.focus();
  });

  function renderTrace(tr) {
    const ol = h('ol', { class: 'pl-trace' });
    let prev = null;
    tr.steps.forEach((s, k) => {
      const vars = tr.vars.length ? tr.vars : Object.keys(s.v || {});
      const ch = k === 0 ? vars : vars.filter((v) => fmt(prev?.[v]) !== fmt(s.v?.[v]));
      ol.append(h('li', {},
        h('span', { class: 'lbl', text: `State ${k + 1}` }), ' ', h('span', { class: 'pl-act', text: k === 0 ? 'Initial state' : s.action }), ' ',
        ch.length ? ch.map((v, i) => [i ? ', ' : '', h('span', { class: 'pl-vn', text: v }), k === 0 ? ` = ${fmt(s.v[v])}` : ` ${fmt(prev[v])}`, k === 0 ? '' : h('span', { 'aria-hidden': 'true', text: ' → ' }), k === 0 ? '' : h('span', { class: 'vh', text: ' becomes ' }), k === 0 ? '' : fmt(s.v[v])]).flat() : h('span', { class: 'muted', text: 'no variable changed (stuttering)' })));
      prev = s.v;
    });
    if (tr.loopAt !== null && tr.loopAt !== undefined) ol.append(h('li', { class: 'pl-loop' }, h('span', { class: 'lbl', text: 'Loop' }), tr.loopAt === tr.steps.length - 1 ? ` stutters for ever in state ${tr.loopAt + 1}` : ` back to state ${tr.loopAt + 1}`));
    return ol;
  }

  function renderReveal() {
    const it = items[cur];
    const st = state[cur];
    reveal.hidden = !st.revealed;
    againB.hidden = !st.revealed;
    revealB.hidden = st.revealed;
    needTag.hidden = st.revealed || !!st.tag;
    revealB.disabled = !st.tag;
    tagSel.disabled = st.revealed;
    if (!st.revealed) { reveal.replaceChildren(); return; }
    const bad = it.item.verdict === 'flawed' || (it.verdict && it.verdict.holds === false);
    const kids = [h('h4', { class: 'pl-h', id: `${uid}-rh`, text: 'What the tools said' })];
    kids.push(h('p', { class: `verdict ${bad ? 'violated' : 'holds'}` }, h('span', { class: 'g', 'aria-hidden': 'true', text: bad ? '✗' : '✓' }), headline(it)));
    if (it.output) kids.push(h('p', { class: 'lbl', text: 'Report from ./tla check' }), h('pre', { class: 'pl-pre pl-out', tabindex: '0' }, it.output.map((l) => `${l}\n`).join('')));
    if (it.trace) kids.push(h('p', { class: 'lbl', text: 'TLC’s trace' }), renderTrace(it.trace));
    const pointed = pointedLines(it);
    const last = it.trace?.steps?.[it.trace.steps.length - 1];
    if (pointed) kids.push(h('p', {}, h('span', { 'aria-hidden': 'true', text: '▸ ' }), `The trace’s last step is ${last.action}. ${actionName(last.action)} is defined on lines ${pointed[0]}–${pointed[1]}, marked ▸ in the listing.`));
    const want = it.item.tags || [];
    const right = want.includes(st.tag);
    kids.push(h('p', { class: `pl-tagres ${right ? 'right' : 'wrong'}` }, h('span', { class: 'g', 'aria-hidden': 'true', text: right ? '✓ ' : '✗ ' }),
      `The item’s tag: `, ...want.map((t, i) => [i ? ', ' : '', h('code', { text: t })]).flat(), `. You predicted `, h('code', { text: st.tag }), right ? '.' : ', which is not it.'));
    if (it.item.revealed_by) kids.push(h('p', { class: 'small', text: `Revealed by ${REVEALED[it.item.revealed_by] || it.item.revealed_by}.` }));
    if (Array.isArray(it.item.lines)) {
      const sc = scoreFlags(st.flags, it.item.lines);
      kids.push(h('p', {}, it.item.lines.length
        ? `The course points at line${it.item.lines.length > 1 ? 's' : ''} ${listRange(it.item.lines)}, marked ◆. You flagged ${sc.hit.length} of ${it.item.lines.length}${sc.extra.length ? `, and ${sc.extra.length} other line${sc.extra.length > 1 ? 's' : ''}` : ''}.`
        : `The course points at no line: there is no flaw to find. ${st.flags.size ? `You flagged ${st.flags.size}; for each, what evidence would settle it?` : 'You flagged none.'}`));
    } else {
      kids.push(h('p', { class: 'small muted', text: 'This item lists no lines to flag. Compare your flags with the definition the trace points at.' }));
    }
    if (it.item.answer) kids.push(h('p', { class: 'lbl', text: 'Answer' }), h('p', { class: 'pl-answer', text: it.item.answer }));
    reveal.replaceChildren(...kids);
    reveal.setAttribute('aria-labelledby', `${uid}-rh`);
  }

  function render() {
    renderHead();
    renderCode();
    tagSel.value = state[cur].tag;
    renderReveal();
  }

  /* ---------- events ---------- */
  pick.addEventListener('change', () => { cur = Number(pick.value); focusLine = 1; render(); announce(fig, `${items[cur].title}: ${items[cur].source.lines.length} lines.`); });
  tagSel.addEventListener('change', () => { state[cur].tag = tagSel.value; renderReveal(); });
  revealB.addEventListener('click', () => {
    const st = state[cur];
    if (!st.tag) return;
    st.revealed = true;
    render();
    reveal.focus();
    const it = items[cur];
    announce(fig, `${headline(it)}. The tag is ${(it.item.tags || []).join(', ') || 'not recorded'}; you predicted ${st.tag}.`);
  });
  againB.addEventListener('click', () => { const st = state[cur]; st.revealed = false; st.tag = ''; render(); tagSel.focus(); announce(fig, 'Hidden. Your flags are kept; predict again.'); });

  /* ---------- assemble ---------- */
  const live = h('div', { class: 'lab-live pl' },
    items.length > 1 ? h('p', { class: 'pl-pick' }, h('label', { class: 'lbl', for: pick.id, text: 'Snippet' }), pick) : null,
    head, msgBox,
    h('h4', { class: 'pl-h', text: '1 · Flag the lines you suspect' }),
    h('div', { class: 'pl-scroll' }, code), flagCount,
    h('h4', { class: 'pl-h', text: '2 · Predict the tag' }),
    h('p', { class: 'pl-pred' }, h('label', { class: 'lbl', for: tagSel.id, text: 'Tag' }), tagSel),
    h('p', { class: 'tt-row' }, revealB, againB), needTag,
    reveal);
  render();
  fig.querySelector('.lab-static').replaceWith(live);
  announce(fig, `${items[cur].title}: ${items[cur].source.lines.length} lines. Flag what you suspect, choose a tag, then reveal.`);
}
