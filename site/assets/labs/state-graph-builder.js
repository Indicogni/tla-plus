// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// State Graph Explorer, builder mode (AUTHORING.md §7.11 Tier B). Loaded by
// state-graph.js only for builder models (labs/models/state-graph/*.json): a
// guarded-command table whose graph is explored exactly, in a Web Worker, by
// state-graph-core.js. Learner edits are said plainly to be unchecked by TLC.

import { compileModel, run, toTla, domainText, parseDomain, parseList, show, STATE_CAP } from './state-graph-core.js';

const put = (el, ...kids) => el.replaceChildren(...kids.flat().filter((k) => k !== null && k !== undefined && k !== false && k !== ''));

/* ================================================================== */
/* The builder: a guarded-command table                               */
/* ================================================================== */

const KIND_LABEL = { same: 'stays the same', eq: 'becomes', in: 'becomes one of', any: 'not mentioned' };

function canonModel(m) {
  return JSON.stringify({
    vars: (m.vars || []).map((v) => [v.name, v.domain, v.init]),
    actions: (m.actions || []).map((a) => [a.name, String(a.guard ?? '').trim(), (m.vars || []).map((v) => {
      const u = a.updates ? a.updates[v.name] : undefined;
      if (u === 'unchanged') return 'u';
      if (u && typeof u.eq === 'string') return ['=', u.eq.trim()];
      if (u && Array.isArray(u.in)) return ['in', u.in.map((x) => x.trim())];
      return 'any';
    })]),
  });
}
const kindOf = (u) => (u === 'unchanged' ? 'same' : u && typeof u.eq === 'string' ? 'eq' : u && Array.isArray(u.in) ? 'in' : 'any');

export function builderUi(fig, api, data, ex) {
  const { h, announce } = api;
  const uid = fig.id || 'sg';
  const lesson = JSON.parse(JSON.stringify(data));
  const original = canonModel(lesson);
  let model = JSON.parse(JSON.stringify(lesson));
  let domText = model.vars.map((v) => domainText(v.domain));
  let inText = new Map(); // `${k}.${var}` -> raw text of a "becomes one of" set
  let seq = 0, worker = null, busy = false, timer = 0;

  const status = h('p', { class: 'sgb-status' });
  const banner = h('p', { class: 'sgb-banner', role: 'note', hidden: true });
  const cross = h('p', { class: 'sgb-cross' });
  const problem = h('div', { class: 'sgb-problem', hidden: true });
  const form = h('div', { class: 'sgb-form' });
  const looseErr = h('p', { class: 'sgb-err' });
  const tla = h('pre', { class: 'sgb-tla', tabindex: '0' });
  const copyB = h('button', { type: 'button', class: 'btn', text: 'Copy TLA+' });
  copyB.addEventListener('click', async () => {
    try { await navigator.clipboard.writeText(toTla(model)); announce(fig, 'TLA+ copied.'); } catch { announce(fig, 'Copying is blocked here: select the text and copy it yourself.'); }
  });
  const tlaBox = h('details', { class: 'sgb-tlabox' }, h('summary', { text: 'This table as TLA+' }),
    h('p', { class: 'small muted', text: 'Written out from your table and not checked here. To check it, save it as a .tla file and run ./tla check on it.' }), tla, h('p', {}, copyB));
  const resetB = h('button', { type: 'button', class: 'btn', text: 'Back to the lesson’s model' });
  const emptyB = h('button', { type: 'button', class: 'btn', text: 'Start an empty model' });
  resetB.addEventListener('click', () => { load(JSON.parse(JSON.stringify(lesson))); announce(fig, 'The lesson’s model is back.'); });
  emptyB.addEventListener('click', () => {
    load({ ...lesson, id: 'MyModel', title: 'Your model', description: '', vars: [{ name: 'x', domain: { range: [0, 2] }, init: 0 }], actions: [] });
    announce(fig, 'An empty model: one variable, x, from 0 to 2, and no actions.');
  });
  const head = h('div', { class: 'sgb-head' },
    h('p', { class: 'sgb-title' }, h('strong', { text: data.title || data.id }), data.description ? ` ${data.description}` : ''));
  const el = h('div', { class: 'sgb' }, head, looseErr, form, h('p', { class: 'tt-row' }, resetB, emptyB), tlaBox);
  const top = h('div', { class: 'sgb-top' }, status, cross, banner, problem);
  ex.el.prepend(top);

  /* ---------- the form ---------- */
  const fid = (...p) => `${uid}-${p.join('-')}`.replace(/[^A-Za-z0-9_-]/g, '_');
  function field(id, labelText, input, note) {
    input.id = id;
    input.setAttribute('aria-describedby', `${id}-err`);
    return h('div', { class: 'sgb-field' }, h('label', { for: id, text: labelText }), input, note ? h('p', { class: 'sgb-note', text: note }) : null, h('p', { class: 'sgb-err', id: `${id}-err` }));
  }
  const textIn = (value, cls, ph) => h('input', { type: 'text', class: `sgb-in ${cls || ''}`, value, spellcheck: 'false', autocomplete: 'off', autocapitalize: 'off', placeholder: ph || '' });

  function build(focusId) {
    const act = document.activeElement;
    const caret = act && act.id === focusId && typeof act.selectionStart === 'number' ? act.selectionStart : null;
    const vars = h('fieldset', { class: 'sgb-vars' }, h('legend', { class: 'lbl', text: 'Variables' }));
    model.vars.forEach((v, k) => {
      const name = textIn(v.name, 'mono');
      name.addEventListener('input', () => {
        const old = model.vars[k].name;
        model.vars[k].name = name.value;
        for (const a of model.actions) if (a.updates && old in a.updates) { a.updates[name.value] = a.updates[old]; delete a.updates[old]; }
        build(name.id); schedule();
      });
      const dom = textIn(domText[k], 'mono', '0..2');
      dom.addEventListener('input', () => {
        domText[k] = dom.value;
        try { model.vars[k].domain = parseDomain(dom.value); } catch { /* reported by check() */ }
        build(dom.id); schedule();
      });
      const init = h('select', { class: 'sgb-in mono' });
      let values = [];
      try { values = domValues(model.vars[k].domain); } catch { values = []; }
      if (values.length && !values.some((x) => x === v.init)) model.vars[k].init = values[0];
      for (const x of values.slice(0, 200)) init.append(h('option', { value: show(x), text: show(x), selected: x === model.vars[k].init }));
      init.addEventListener('change', () => { model.vars[k].init = values.find((x) => show(x) === init.value); schedule(); });
      const rm = h('button', { type: 'button', class: 'btn sgb-x', 'aria-label': `Remove variable ${v.name || k + 1}`, text: '×' });
      rm.addEventListener('click', () => {
        const [gone] = model.vars.splice(k, 1); domText.splice(k, 1);
        for (const a of model.actions) if (a.updates) delete a.updates[gone.name];
        build(); schedule(); announce(fig, `Variable ${gone.name} removed.`);
      });
      vars.append(h('div', { class: 'sgb-var' },
        field(fid('v', k, 'name'), 'Name', name, v.note), field(fid('v', k, 'dom'), 'Values', dom), field(fid('v', k, 'init'), 'Starts at', init), rm));
    });
    const addV = h('button', { type: 'button', class: 'btn', text: '+ Variable' });
    addV.addEventListener('click', () => {
      let n = 1; while (model.vars.some((v) => v.name === `v${n}`)) n++;
      model.vars.push({ name: `v${n}`, domain: { range: [0, 1] }, init: 0 });
      domText.push('0..1');
      for (const a of model.actions) (a.updates ||= {})[`v${n}`] = 'unchanged';
      build(fid('v', model.vars.length - 1, 'name')); schedule();
    });
    vars.append(h('p', {}, addV));

    const acts = h('div', { class: 'sgb-acts' }, h('p', { class: 'lbl', text: 'Actions' }));
    model.actions.forEach((a, k) => {
      const name = textIn(a.name, 'mono sgb-aname');
      name.addEventListener('input', () => { model.actions[k].name = name.value; schedule(); });
      const guard = textIn(a.guard ?? '', 'mono', 'TRUE');
      guard.addEventListener('input', () => { model.actions[k].guard = guard.value; schedule(); });
      const rm = h('button', { type: 'button', class: 'btn sgb-x', 'aria-label': `Remove action ${a.name || k + 1}`, text: '×' });
      rm.addEventListener('click', () => { const [gone] = model.actions.splice(k, 1); inText = new Map(); build(); schedule(); announce(fig, `Action ${gone.name} removed.`); });
      const ups = h('div', { class: 'sgb-ups', role: 'group', 'aria-label': `What ${a.name || 'this action'} changes` });
      for (const v of model.vars) {
        const u = a.updates ? a.updates[v.name] : undefined;
        const kd = kindOf(u);
        const sid = fid('a', k, 'u', v.name);
        const s = h('select', { class: 'sgb-in sgb-kind', id: sid, 'aria-describedby': `${sid}-x-err` },
          Object.entries(KIND_LABEL).map(([key, t]) => h('option', { value: key, text: t, selected: key === kd })));
        const ix = textIn(kd === 'eq' ? u.eq : kd === 'in' ? (inText.get(`${k}.${v.name}`) ?? `{${u.in.join(', ')}}`) : '', 'mono sgb-ex', kd === 'in' ? '{0, 1}' : v.name);
        ix.id = `${sid}-x`;
        ix.setAttribute('aria-label', `${v.name} ${KIND_LABEL[kd]}`);
        ix.setAttribute('aria-describedby', `${sid}-x-err`);
        ix.hidden = kd === 'same' || kd === 'any';
        s.addEventListener('change', () => {
          const nk = s.value;
          model.actions[k].updates ||= {};
          model.actions[k].updates[v.name] = nk === 'same' ? 'unchanged' : nk === 'eq' ? { eq: v.name } : nk === 'in' ? { in: [v.name] } : undefined;
          if (nk === 'any') delete model.actions[k].updates[v.name];
          inText.delete(`${k}.${v.name}`);
          build(nk === 'eq' || nk === 'in' ? ix.id : s.id); schedule();
        });
        ix.addEventListener('input', () => {
          const up = model.actions[k].updates;
          if (s.value === 'eq') up[v.name] = { eq: ix.value };
          else {
            inText.set(`${k}.${v.name}`, ix.value);
            try { up[v.name] = { in: parseList(ix.value).srcs }; } catch { /* reported by check() */ }
          }
          schedule();
        });
        ups.append(h('div', { class: 'sgb-up' }, h('label', { for: sid, class: 'mono sgb-prime', text: `${v.name}′` }), s, ix, h('p', { class: 'sgb-err', id: `${sid}-x-err` })));
      }
      acts.append(h('div', { class: 'sgb-act' },
        h('div', { class: 'sgb-ah' }, field(fid('a', k, 'name'), `Action ${k + 1}`, name), rm),
        field(fid('a', k, 'guard'), 'Allowed when', guard),
        h('p', { class: 'lbl sgb-wc', text: 'What changes' }), ups));
    });
    const addA = h('button', { type: 'button', class: 'btn', text: '+ Action' });
    addA.addEventListener('click', () => {
      let n = model.actions.length + 1; while (model.actions.some((a) => a.name === `Action${n}`)) n++;
      model.actions.push({ name: `Action${n}`, guard: 'TRUE', updates: Object.fromEntries(model.vars.map((v) => [v.name, 'unchanged'])) });
      build(fid('a', model.actions.length - 1, 'name')); schedule();
    });
    acts.append(h('p', {}, addA));
    put(form, vars, acts);
    if (focusId) {
      const f = document.getElementById(focusId);
      if (f) { f.focus(); if (f.setSelectionRange && typeof f.value === 'string') { const n = caret ?? f.value.length; try { f.setSelectionRange(n, n); } catch { /* not a text field */ } } }
    }
    paintErrors(lastErrors);
  }

  /* ---------- checking and exploring ---------- */
  let lastErrors = [];
  function check() {
    const errs = [];
    domText.forEach((t, k) => { try { parseDomain(t); } catch (e) { errs.push({ path: `vars.${k}.domain`, msg: e.message }); } });
    model.actions.forEach((a, k) => model.vars.forEach((v) => {
      const raw = inText.get(`${k}.${v.name}`);
      if (raw !== undefined && kindOf(a.updates?.[v.name]) === 'in') { try { const l = parseList(raw); if (!l.trees.length) errs.push({ path: `actions.${k}.updates.${v.name}`, msg: 'This set is empty, so the action can never happen. Is that what you meant?' }); } catch (e) { errs.push({ path: `actions.${k}.updates.${v.name}`, msg: e.message }); } }
    }));
    const c = compileModel(model);
    return { c, errs: [...errs, ...c.errors.filter((e) => !errs.some((x) => x.path === e.path))] };
  }
  function paintErrors(errs) {
    for (const p of form.querySelectorAll('.sgb-err')) p.textContent = '';
    for (const i of form.querySelectorAll('[aria-invalid]')) i.removeAttribute('aria-invalid');
    const loose = [];
    for (const e of errs) {
      let inp = null, errId = null, m;
      if ((m = /^vars\.(\d+)\.(name|domain|init)$/.exec(e.path))) { const id = fid('v', m[1], { name: 'name', domain: 'dom', init: 'init' }[m[2]]); inp = id; errId = `${id}-err`; }
      else if ((m = /^actions\.(\d+)\.(name|guard)$/.exec(e.path))) { const id = fid('a', m[1], m[2]); inp = id; errId = `${id}-err`; }
      else if ((m = /^actions\.(\d+)\.updates\.(.+)$/.exec(e.path))) { const sid = fid('a', m[1], 'u', m[2]); inp = document.getElementById(`${sid}-x`)?.hidden === false ? `${sid}-x` : sid; errId = `${sid}-x-err`; }
      const p = errId && document.getElementById(errId);
      if (p) { p.textContent = p.textContent ? `${p.textContent} ${e.msg}` : e.msg; document.getElementById(inp)?.setAttribute('aria-invalid', 'true'); } else loose.push(e.msg);
    }
    looseErr.textContent = loose.join(' ');
  }

  function schedule() { clearTimeout(timer); timer = setTimeout(recompute, 220); }
  function recompute() {
    const { c, errs } = check();
    lastErrors = errs;
    paintErrors(errs);
    tla.textContent = toTla(model);
    const mine = canonModel(model) !== original;
    put(cross, mine
      ? h('span', {}, h('strong', { text: 'Your edits are not cross-checked against TLC. ' }), 'The builder computes this graph exactly from your table, but only TLC checks TLA+.')
      : h('span', {}, 'This is the lesson’s model. CI checks that it reaches the same states and steps as its TLA+ twin in TLC', data.twin ? [' (', h('code', { text: data.twin }), ')'] : '', '.'));
    banner.hidden = !c.blanks.length;
    if (c.blanks.length) {
      put(banner, h('strong', { text: 'TLC would refuse to run this. ' }), 'See ', h('a', { href: `${api.BASE}02-02`, text: '02-02' }), `. ${c.blanks.map((b) => `${b.action} does not mention ${b.var}′`).join('; ')}, so here ${c.blanks.length === 1 ? 'it' : 'each'} may take any of its values.`);
    }
    if (errs.length) {
      status.textContent = `${errs.length} ${errs.length === 1 ? 'field needs' : 'fields need'} fixing before the graph can update. The graph below is from the last table that worked.`;
      ex.el.classList.add('stale');
      return;
    }
    status.textContent = 'Exploring…';
    const s = ++seq;
    const done = (res) => {
      if (res.seq !== seq) return;
      busy = false;
      ex.el.classList.remove('stale');
      if (!res.data) { status.textContent = res.errors.map((e) => e.msg).join(' '); return; }
      display(res.data);
    };
    if (busy && worker) { worker.terminate(); worker = null; }
    if (!worker) {
      try {
        worker = new Worker(`${api.BASE}assets/labs/state-graph-worker.js`, { type: 'module' });
        worker.onmessage = (e) => done(e.data);
        worker.onerror = () => { worker = null; busy = false; done({ seq: s, ...local() }); };
      } catch { worker = null; }
    }
    busy = true;
    if (worker) worker.postMessage({ seq: s, model: JSON.parse(JSON.stringify(model)) });
    else done({ seq: s, ...local() });
  }
  function local() {
    const { compiled, data: d } = run(model, { cap: STATE_CAP });
    return { ok: compiled.ok, errors: compiled.errors, blanks: compiled.blanks, data: d };
  }
  let first = true;
  function display(d) {
    const n = d.states.length;
    status.textContent = `${n} ${n === 1 ? 'state' : 'states'} and ${d.edges.length} ${d.edges.length === 1 ? 'step' : 'steps'} reachable from the start${d.truncated ? `, stopped at the builder’s cap of ${STATE_CAP} ${d.truncated === 'edges' ? 'states or its cap on steps' : 'states'}` : ''}.`;
    problem.hidden = !d.error && !d.outside.length;
    put(problem, 
      d.error ? h('p', {}, h('strong', { text: 'TLC would stop with an error here. ' }), `In state ${d.error.state}, ${d.error.action}${d.error.path === 'guard' ? '’s condition' : `, ${String(d.error.path).replace('updates.', '')}′`}: ${d.error.msg}`) : null,
      d.outside.length ? h('p', {}, `${d.outside.slice(0, 3).map((o) => `State ${o.id} has ${o.var} = ${show(o.value)}`).join('; ')}${d.outside.length > 3 ? `, and ${d.outside.length - 3} more` : ''}: outside the values you gave. The builder does not explore past such a state. In TLC, an invariant like TypeOK would report it.`) : null);
    ex.setData(d, { speak: !first, label: '' });
    if (!first) announce(fig, status.textContent);
    first = false;
  }

  function load(m) {
    model = m;
    domText = model.vars.map((v) => domainText(v.domain));
    inText = new Map();
    build();
    recompute();
  }

  return { el, start: () => load(model) };
}

function domValues(d) {
  if (d && d.bool) return [false, true];
  if (d && Array.isArray(d.range)) { const [lo, hi] = d.range; if (hi - lo > 10000) return []; return Array.from({ length: Math.max(0, hi - lo + 1) }, (_, k) => lo + k); }
  if (d && Array.isArray(d.values)) return d.values.slice();
  return [];
}
