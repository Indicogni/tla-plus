// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Trace Theater (AUTHORING.md §9.3, §9.4). One card per state, changed
// variables only ("big 7 → 4 · changed"), a focus-variable filter, explicit
// stuttering, and lasso tails labelled "back to state k". The lesson's trace
// comes from TLC at build time; learners can also open their own TLC output or
// -dumpTrace json file. That file is parsed in a Web Worker (5 MB cap), is
// rendered with textContent only, and never leaves the browser.

import { parseTrace, changedAt, show, verdictText, MAX_BYTES } from './trace-parse.js';

const WORKER_TIMEOUT_MS = 15000;

export function mount(fig, data, api) {
  const { h, announce, reduced, BASE } = api;
  const lessonModel = parseTrace(JSON.stringify(data));
  if (!lessonModel.ok) { announce(fig, lessonModel.error); return; }

  let model = lessonModel;
  let source = { kind: 'lesson', name: data.key || '' };
  let cur = 0;
  let focus = -1;         // index of the focus variable, or -1 for all
  let showAll = false;    // show unchanged variables on every card

  /* ---------- controls ---------- */
  const verdict = h('p', { class: 'verdict' });
  const src = h('p', { class: 'tt-src' });
  const prevB = h('button', { type: 'button', class: 'btn', 'aria-label': 'Previous state' }, h('span', { 'aria-hidden': 'true', text: '←' }), ' Previous');
  const nextB = h('button', { type: 'button', class: 'btn', 'aria-label': 'Next state' }, 'Next ', h('span', { 'aria-hidden': 'true', text: '→' }));
  const counter = h('span', { class: 'lbl tt-count' });
  const sel = h('select', { class: 'btn tt-focus', id: `${fig.id}-focus` });
  const selL = h('label', { class: 'lbl', for: sel.id, text: 'Focus' });
  const all = h('input', { type: 'checkbox', id: `${fig.id}-all` });
  const allL = h('label', { class: 'tt-check', for: all.id }, all, ' Unchanged too');
  const ctl = h('div', { class: 'lab-ctl' }, prevB, nextB, counter, h('span', { class: 'tt-f' }, selL, sel), allL);
  const list = h('ol', { class: 'tt-steps', 'aria-label': 'Trace, one card per state' });
  const live = h('div', {
    class: 'lab-live tt', tabindex: '0', role: 'group',
    'aria-label': 'Trace Theater. Left and right arrows move between states, Home and End jump to the ends, slash focuses the variable filter.',
  }, h('div', { class: 'tt-head' }, verdict, src), ctl, list);

  /* ---------- open your own trace ---------- */
  const file = h('input', { type: 'file', accept: '.txt,.log,.out,.json,text/plain,application/json' });
  const fileB = h('label', { class: 'btn filebtn' }, 'Choose a file', file);
  const paste = h('textarea', { rows: '5', spellcheck: 'false', id: `${fig.id}-paste`, placeholder: 'State 1: <Initial predicate>\n/\\ x = 0' });
  const pasteB = h('button', { type: 'button', class: 'btn', text: 'Show pasted trace' });
  const msg = h('p', { class: 'tt-msg', role: 'status' });
  const resetB = h('button', { type: 'button', class: 'btn', text: 'Back to the lesson’s trace', hidden: true });
  const drop = h('div', { class: 'tt-drop' },
    h('p', {}, h('strong', { text: 'Drop a file here' }), ' or ', fileB),
    h('p', { class: 'muted small', text: `TLC's console output (plain or -tool), a -dumpTrace json file, or a trace file from this course. Up to ${MAX_BYTES / 1024 / 1024} MB. It is read in this browser by a background worker and never uploaded.` }));
  const open = h('details', { class: 'tt-open' },
    h('summary', { text: 'Open your own trace' }),
    drop,
    h('label', { class: 'paste-l', for: paste.id, text: 'Or paste TLC’s output' }), paste,
    h('p', { class: 'tt-row' }, pasteB, resetB), msg);
  live.append(open);

  /* ---------- rendering ---------- */
  const val = (k, i) => show(model.steps[k].vals[i]);

  function renderSteps() {
    list.replaceChildren();
    model.steps.forEach((st, k) => {
      const ch = new Set(changedAt(model, k));
      const rows = [];
      model.vars.forEach((name, i) => {
        if (focus >= 0 && i !== focus) return;
        const changed = k > 0 && ch.has(i);
        const keep = k === 0 || changed || showAll || focus >= 0 || k === cur;
        if (!keep) return;
        const v = k === 0 || !changed
          ? [h('span', { class: 'tt-eq', text: '= ' }), val(k, i)]
          : [val(k - 1, i), h('span', { class: 'tt-arrow', 'aria-hidden': 'true', text: ' → ' }), h('span', { class: 'vh', text: ' becomes ' }), val(k, i)];
        rows.push(h('li', { class: changed ? 'tt-v ch' : k > 0 ? 'tt-v un' : 'tt-v' },
          h('span', { class: 'tt-name', text: name }), ' ', h('span', { class: 'tt-val' }, ...v),
          changed ? h('span', { class: 'tt-tag', text: ' · changed' }) : (k > 0 ? h('span', { class: 'tt-tag', text: ' · unchanged' }) : null)));
      });
      if (k > 0 && !ch.size) rows.push(h('li', { class: 'tt-v tt-stut', text: 'No variable changed: a stuttering step.' }));
      else if (k > 0 && focus >= 0 && !ch.has(focus) && !rows.length) rows.push(h('li', { class: 'tt-v muted', text: `${model.vars[focus]} unchanged` }));
      const go = h('button', { type: 'button', class: 'tt-go', 'data-k': String(k) },
        h('span', { class: 'tt-n', text: `State ${st.n}` }), h('span', { class: 'tt-act', text: k === 0 ? 'Initial state' : st.action || '(unnamed action)' }));
      go.addEventListener('click', () => goTo(k));
      list.append(h('li', { class: 'tt-step', 'data-k': String(k) }, go, rows.length ? h('ul', { class: 'tt-vars' }, rows) : null));
    });
    if (model.loop) {
      const last = model.steps[model.steps.length - 1];
      let li;
      if (model.loop.stutter) {
        li = h('li', { class: 'tt-step tt-loop' },
          h('p', { class: 'tt-go tt-static' }, h('span', { class: 'tt-n' }, h('span', { 'aria-hidden': 'true', text: '↻ ' }), 'Loop'), h('span', { class: 'tt-act', text: 'Stuttering' })),
          h('p', { class: 'tt-v', text: `From state ${last.n} on, nothing changes, forever. Every step is a stuttering step.` }));
      } else {
        const target = model.steps.findIndex((s) => s.n === model.loop.to);
        const back = h('button', { type: 'button', class: 'btn tt-back', text: `Go to state ${model.loop.to}`, disabled: target < 0 });
        back.addEventListener('click', () => goTo(target));
        li = h('li', { class: 'tt-step tt-loop' },
          h('p', { class: 'tt-go tt-static' }, h('span', { class: 'tt-n' }, h('span', { 'aria-hidden': 'true', text: '↩ ' }), 'Loop'), h('span', { class: 'tt-act', text: model.loop.action || '(unnamed action)' })),
          h('p', { class: 'tt-v' }, `Back to state ${model.loop.to}, and round again forever. `, back));
      }
      list.append(li);
    }
  }

  function renderHead() {
    const v = model.verdict;
    verdict.replaceChildren();
    verdict.className = v ? 'verdict violated' : 'verdict';
    verdict.hidden = !v;
    if (v) verdict.append(h('span', { class: 'g', 'aria-hidden': 'true', text: '✗' }), verdictText(v), model.loop ? ' · loop' : '');
    const n = model.steps.length;
    const what = `${n} ${n === 1 ? 'state' : 'states'}, ${Math.max(0, n - 1)} ${n === 2 ? 'step' : 'steps'}`;
    src.replaceChildren(source.kind === 'lesson'
      ? `TLC’s trace for ${source.name}. ${what}.`
      : `Your trace${source.name ? ` (${source.name})` : ''}, read as ${FORMAT[model.format] || model.format}. ${what}.`);
    for (const note of model.notes) src.append(h('span', { class: 'tt-note', text: ` ${note}` }));
    sel.replaceChildren(h('option', { value: '-1', text: 'All variables' }), ...model.vars.map((name, i) => h('option', { value: String(i), text: name })));
    sel.value = String(focus);
  }

  function paint(speak) {
    [...list.children].forEach((li) => {
      const k = Number(li.dataset.k);
      const on = li.dataset.k !== undefined && k === cur;
      li.classList.toggle('cur', on);
      const b = li.querySelector('.tt-go[data-k]');
      if (b) { if (on) b.setAttribute('aria-current', 'step'); else b.removeAttribute('aria-current'); }
    });
    counter.textContent = `State ${cur + 1} of ${model.steps.length}`;
    prevB.disabled = cur === 0;
    nextB.disabled = cur === model.steps.length - 1;
    const li = list.children[cur];
    if (speak && li) {
      // Scroll inside the list only; never move the page.
      const top = li.offsetTop - list.offsetTop, bottom = top + li.offsetHeight;
      if (top < list.scrollTop) list.scrollTo({ top, behavior: reduced() ? 'auto' : 'smooth' });
      else if (bottom > list.scrollTop + list.clientHeight) list.scrollTo({ top: bottom - list.clientHeight, behavior: reduced() ? 'auto' : 'smooth' });
    }
    if (speak) announce(fig, describe(cur));
  }

  function describe(k) {
    const st = model.steps[k];
    const idx = focus >= 0 ? [focus] : model.vars.map((_, i) => i);
    if (k === 0) return `State ${st.n}, the initial state: ${idx.map((i) => `${model.vars[i]} = ${val(0, i)}`).join(', ')}.`;
    const ch = changedAt(model, k).filter((i) => idx.includes(i));
    const what = ch.length ? ch.map((i) => `${model.vars[i]} ${val(k - 1, i)} becomes ${val(k, i)}`).join(', ') : (focus >= 0 ? `${model.vars[focus]} unchanged` : 'no variable changed, a stuttering step');
    let tail = '';
    if (k === model.steps.length - 1 && model.loop) tail = model.loop.stutter ? ' Then it stutters forever.' : ` Then back to state ${model.loop.to}.`;
    return `State ${st.n}, ${st.action || 'unnamed action'}: ${what}.${tail}`;
  }

  function goTo(k, speak = true) {
    if (k < 0 || k >= model.steps.length) return;
    const rerender = !showAll && focus < 0 && k !== cur; // the current card shows every variable
    cur = k;
    if (rerender) renderSteps();
    paint(speak);
  }

  function load(m, s) {
    model = m;
    source = s;
    cur = 0;
    focus = -1;
    renderHead();
    renderSteps();
    paint(false);
    resetB.hidden = s.kind === 'lesson';
  }

  /* ---------- events ---------- */
  prevB.addEventListener('click', () => goTo(cur - 1));
  nextB.addEventListener('click', () => goTo(cur + 1));
  sel.addEventListener('change', () => { focus = Number(sel.value); renderSteps(); paint(false); announce(fig, focus < 0 ? 'Showing all variables.' : `Following ${model.vars[focus]} through the trace.`); });
  all.addEventListener('change', () => { showAll = all.checked; renderSteps(); paint(false); });
  live.addEventListener('keydown', (e) => {
    const t = e.target;
    if (t.closest('.tt-open') || t === sel || e.altKey || e.ctrlKey || e.metaKey) return;
    const k = { ArrowRight: cur + 1, ArrowDown: cur + 1, ArrowLeft: cur - 1, ArrowUp: cur - 1, Home: 0, End: model.steps.length - 1 }[e.key];
    if (k !== undefined) { e.preventDefault(); goTo(Math.max(0, Math.min(model.steps.length - 1, k))); return; }
    if (e.key === '/') { e.preventDefault(); sel.focus(); }
  });

  function parseInWorker(payload, name) {
    let w;
    try { w = new Worker(`${BASE}assets/labs/trace-worker.js`, { type: 'module' }); } catch {
      msg.textContent = 'This browser cannot start the background worker that reads trace files, so nothing was read.';
      return;
    }
    msg.textContent = 'Reading…';
    const timer = setTimeout(() => { w.terminate(); msg.textContent = 'Reading took too long and was stopped. Try a smaller part of the output.'; }, WORKER_TIMEOUT_MS);
    w.onmessage = (e) => {
      clearTimeout(timer);
      w.terminate();
      const m = e.data;
      if (!m || !m.ok) { msg.textContent = (m && m.error) || 'The trace could not be read.'; return; }
      load(m, { kind: 'mine', name });
      msg.textContent = `Showing your trace: ${m.steps.length} ${m.steps.length === 1 ? 'state' : 'states'}.`;
      announce(fig, `Loaded your trace. ${describe(0)}`);
      live.focus();
    };
    w.onerror = () => { clearTimeout(timer); w.terminate(); msg.textContent = 'The background worker failed, so nothing was read.'; };
    w.postMessage(payload);
  }

  function takeFile(f) {
    if (!f) return;
    if (f.size > MAX_BYTES) { msg.textContent = `That file is ${(f.size / 1024 / 1024).toFixed(1)} MB. The limit is ${MAX_BYTES / 1024 / 1024} MB: save only the part of TLC's output that holds the trace.`; return; }
    parseInWorker({ file: f }, f.name.slice(0, 80));
  }
  file.addEventListener('change', () => { takeFile(file.files && file.files[0]); file.value = ''; });
  pasteB.addEventListener('click', () => {
    const text = paste.value;
    if (text.length > MAX_BYTES) { msg.textContent = `The pasted text is over ${MAX_BYTES / 1024 / 1024} MB.`; return; }
    parseInWorker({ text }, 'pasted');
  });
  resetB.addEventListener('click', () => { load(lessonModel, { kind: 'lesson', name: data.key || '' }); msg.textContent = 'Back to the lesson’s trace.'; live.focus(); });
  // Drag and drop anywhere on the lab.
  let depth = 0;
  fig.addEventListener('dragenter', (e) => { if (hasFile(e)) { e.preventDefault(); depth++; fig.classList.add('tt-dragging'); } });
  fig.addEventListener('dragover', (e) => { if (hasFile(e)) { e.preventDefault(); e.dataTransfer.dropEffect = 'copy'; } });
  fig.addEventListener('dragleave', () => { depth = Math.max(0, depth - 1); if (!depth) fig.classList.remove('tt-dragging'); });
  fig.addEventListener('drop', (e) => {
    if (!hasFile(e)) return;
    e.preventDefault();
    depth = 0;
    fig.classList.remove('tt-dragging');
    open.open = true;
    takeFile(e.dataTransfer.files[0]);
  });

  fig.querySelector('.lab-static').replaceWith(live);
  // The build's static trace list duplicates the cards; keep the table, drop the list.
  const staticTrace = fig.querySelector('.lab-trace');
  if (staticTrace) staticTrace.hidden = true;
  load(lessonModel, source);
  announce(fig, `Trace loaded: ${model.steps.length} states. Use the arrow keys to step through it.`);
}

const FORMAT = { 'tlc-text': 'TLC console output', 'tlc-tool': 'TLC -tool output', 'tlc-json': 'a -dumpTrace json file', 'engine-json': 'a course trace file', 'lab-json': 'lab data' };

function hasFile(e) {
  return !!(e.dataTransfer && [...(e.dataTransfer.types || [])].includes('Files'));
}
