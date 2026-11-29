// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Page behaviour for the course site. Everything here enhances server-rendered
// HTML; with JS off, every page still shows its prose, code, reveals and cards.
// Storage: one localStorage key, tla-plus:v1, every access wrapped (§9.7).

const KEY = 'tla-plus:v1';
const BASE = '/learn/tla-plus/';
const DAY = 86400000;
const BOXES = [1, 3, 7, 21];

/* ---------------- storage ---------------- */

function fresh() {
  return { lessons: {}, commits: {}, confidence: {}, exercises: {}, hints: {}, review: {}, theme: 'auto', symbols: 'ascii', imports: [] };
}
function load() {
  const st = fresh();
  try {
    const raw = JSON.parse(localStorage.getItem(KEY) || 'null');
    if (raw && typeof raw === 'object') {
      for (const k of ['lessons', 'commits', 'confidence', 'exercises', 'hints', 'review']) if (raw[k] && typeof raw[k] === 'object' && !Array.isArray(raw[k])) st[k] = raw[k];
      if (['auto', 'light', 'dark'].includes(raw.theme)) st.theme = raw.theme;
      if (['ascii', 'typeset'].includes(raw.symbols)) st.symbols = raw.symbols;
      if (Array.isArray(raw.imports)) st.imports = raw.imports;
    }
  } catch { /* blocked or corrupt: start fresh, never throw */ }
  return st;
}
function save(st) {
  try { localStorage.setItem(KEY, JSON.stringify(st)); return true; } catch { return false; }
}
function update(fn) { const st = load(); fn(st); save(st); return st; }

/* ---------------- helpers ---------------- */

const $ = (sel, root = document) => root.querySelector(sel);
const $$ = (sel, root = document) => [...root.querySelectorAll(sel)];
function h(tag, props = {}, ...kids) {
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
function announce(msg) {
  const live = $('#live');
  if (!live) return;
  live.textContent = '';
  setTimeout(() => { live.textContent = msg; }, 30);
}
// Our own build output (same origin) as DOM nodes, without innerHTML.
function fragment(html) {
  const doc = new DOMParser().parseFromString(`<div>${html}</div>`, 'text/html');
  const f = document.createDocumentFragment();
  for (const n of [...doc.body.firstChild.childNodes]) f.append(document.importNode(n, true));
  return f;
}
async function getJson(path) {
  if (!path.startsWith(BASE)) throw new Error('unexpected path');
  const r = await fetch(path, { credentials: 'same-origin' });
  if (!r.ok) throw new Error(`${r.status}`);
  return r.json();
}
const today = () => Math.floor(Date.now() / DAY);
const fmtDate = (t) => { try { return new Date(t).toISOString().slice(0, 10); } catch { return ''; } };

/* ---------------- theme and symbols ---------------- */

function applyTheme(t) {
  const d = document.documentElement;
  if (t === 'light' || t === 'dark') d.setAttribute('data-theme', t); else d.removeAttribute('data-theme');
  $$('[data-theme-set]').forEach((b) => b.setAttribute('aria-pressed', String(b.dataset.themeSet === t)));
}
function applySymbols(s) {
  const d = document.documentElement;
  if (s === 'typeset') d.setAttribute('data-symbols', 'typeset'); else d.removeAttribute('data-symbols');
  $$('[data-symbols-toggle]').forEach((b) => b.setAttribute('aria-pressed', String(s === 'typeset')));
}
function initPrefs() {
  const prefs = $('.prefs');
  if (!prefs) return;
  const st = load();
  applyTheme(st.theme);
  applySymbols(st.symbols);
  prefs.hidden = false;
  $$('[data-theme-set]').forEach((b) => b.addEventListener('click', () => {
    const t = b.dataset.themeSet;
    update((s) => { s.theme = t; });
    applyTheme(t);
    announce(`Theme: ${t}`);
  }));
  $$('[data-symbols-toggle]').forEach((b) => b.addEventListener('click', () => {
    const s = load().symbols === 'typeset' ? 'ascii' : 'typeset';
    update((x) => { x.symbols = s; });
    applySymbols(s);
    announce(s === 'typeset' ? 'Operators shown as typeset symbols' : 'Operators shown as ASCII');
  }));
}

/* ---------------- copy buttons and strip ---------------- */

async function copyText(text) {
  try { await navigator.clipboard.writeText(text); return true; } catch {
    const ta = h('textarea', { class: 'vh', 'aria-hidden': 'true' });
    ta.value = text;
    document.body.append(ta);
    ta.select();
    let ok = false;
    try { ok = document.execCommand('copy'); } catch { ok = false; }
    ta.remove();
    return ok;
  }
}
function initCopy() {
  $$('button.copy').forEach((b) => {
    b.hidden = false;
    b.addEventListener('click', async () => {
      const box = b.closest('.code, .out');
      const text = b.dataset.copy ?? box?.querySelector('pre')?.dataset.ascii ?? '';
      const ok = await copyText(text);
      const was = b.textContent;
      b.textContent = ok ? 'Copied' : 'Press Ctrl+C';
      announce(ok ? 'Copied to the clipboard' : 'Copy failed; select the text instead');
      setTimeout(() => { b.textContent = was; }, 1600);
    });
  });
  const strip = $('.strip');
  const tog = strip && $('.strip-toggle', strip);
  if (tog) {
    tog.hidden = false;
    const set = (collapsed) => {
      strip.classList.toggle('collapsed', collapsed);
      tog.setAttribute('aria-expanded', String(!collapsed));
      tog.textContent = collapsed ? 'Show' : 'Hide';
    };
    set(window.matchMedia('(max-width: 760px)').matches);
    tog.addEventListener('click', () => set(!strip.classList.contains('collapsed')));
  }
}

/* ---------------- commits ---------------- */

function bandFor(guess, answer) {
  if (guess === answer) return 'exact';
  if (Math.abs(guess - answer) <= Math.abs(answer) * 0.1) return 'close';
  if (guess < answer / 2) return 'low';
  if (guess > answer * 2) return 'high';
  return 'other';
}
const BAND_WORD = { exact: 'Exactly right.', close: 'Close: within 10 %.', low: 'Too low.', high: 'Too high.', other: 'Not quite.' };

function initCommit(box) {
  const lesson = box.dataset.lesson || '';
  const cid = box.dataset.commit;
  const key = `${lesson}:${cid}`;
  const kind = box.dataset.kind;
  const answers = $('.commit-answers', box);
  const reveals = $$(`.reveal[data-reveal-for="${CSS.escape(cid)}"]`, box.closest('article') || document);
  const choices = $('.choices', box);
  const hide = () => { answers.hidden = true; reveals.forEach((r) => { r.hidden = true; }); };
  hide();

  const form = h('form', { class: 'commit-form', novalidate: true });
  const legendId = `${key.replace(/[^a-z0-9]/gi, '-')}-l`;
  if (kind === 'choice' && choices) {
    const fs = h('fieldset', {}, h('legend', { id: legendId, text: 'Your answer' }));
    $$('li', choices).forEach((li) => {
      const ct = $('.ct', li).cloneNode(true);
      fs.append(h('label', { class: 'opt' }, h('input', { type: 'radio', name: `c-${key}`, value: li.dataset.choice }), $('.ck', li).cloneNode(true), ct));
    });
    form.append(fs);
    choices.hidden = true;
  } else {
    const id = `${legendId}-n`;
    form.append(h('fieldset', {}, h('legend', { text: 'Your answer' }),
      h('label', { for: id, class: 'vh', text: 'Your answer, a whole number' }),
      h('input', { id, class: 'num-in', type: 'text', inputmode: 'numeric', autocomplete: 'off', pattern: '-?[0-9,]*' })));
    const nh = $('.numhint', box);
    if (nh) nh.hidden = true;
  }
  const conf = h('fieldset', { class: 'conf' }, h('legend', { text: 'How sure are you?' }));
  for (const c of [60, 75, 90]) conf.append(h('label', { class: 'opt' }, h('input', { type: 'radio', name: `k-${key}`, value: String(c) }), `${c} %`));
  form.append(h('fieldset', {}, conf));
  const msg = h('p', { class: 'form-msg', role: 'status', 'aria-live': 'polite' });
  form.append(h('button', { type: 'submit', class: 'btn primary', text: 'Commit' }), msg);
  answers.before(form);

  const result = h('p', { class: 'result', hidden: true });
  const again = h('button', { type: 'button', class: 'again', text: 'Answer again', hidden: true });
  answers.before(result, again);

  function show(rec, conf2, moveFocus) {
    form.hidden = true;
    let picked, right, word;
    if (kind === 'choice') {
      const li = choices && $(`li[data-choice="${CSS.escape(rec.answer)}"]`, choices);
      const letter = li ? $('.ck', li).textContent : rec.answer;
      right = !!rec.correct;
      picked = rec.answer;
      word = `You picked ${letter} at ${conf2} %. ${right ? 'Correct.' : 'Not this time.'}`;
    } else {
      right = rec.band === 'exact' || rec.band === 'close';
      picked = rec.band;
      word = `You said ${rec.answer} at ${conf2} %. ${BAND_WORD[rec.band] || ''}`;
    }
    result.className = `result ${right ? 'right' : 'wrong'}`;
    result.replaceChildren(h('span', { class: 'g', 'aria-hidden': 'true', text: right ? '✓' : '✗' }), h('span', { text: word }));
    result.hidden = false;
    again.hidden = false;
    answers.hidden = false;
    $$('.feedback [data-for]', answers).forEach((d) => d.classList.toggle('picked', d.dataset.for === picked));
    reveals.forEach((r) => { r.hidden = false; });
    if (moveFocus) {
      const target = reveals[0] ? $('.reveal-h', reveals[0]) : result;
      if (!reveals[0]) result.setAttribute('tabindex', '-1');
      target.focus();
      announce(`Committed. ${word} The reveal is open${reveals[0] ? ' below' : ''}.`);
    }
  }

  form.addEventListener('submit', (e) => {
    e.preventDefault();
    const c = form.querySelector(`input[name="k-${CSS.escape(key)}"]:checked`);
    let rec;
    if (kind === 'choice') {
      const a = form.querySelector(`input[name="c-${CSS.escape(key)}"]:checked`);
      if (!a || !c) { msg.textContent = 'Pick an answer and how sure you are, then commit.'; return; }
      const li = $(`li[data-choice="${CSS.escape(a.value)}"]`, choices);
      rec = { answer: a.value, correct: li.hasAttribute('data-correct') };
    } else {
      const v = $('.num-in', form).value.replace(/[,\s]/g, '');
      if (!/^-?\d+$/.test(v) || !c) { msg.textContent = 'Enter a whole number and pick how sure you are, then commit.'; return; }
      const ans = Number(box.dataset.answer);
      const band = bandFor(Number(v), ans);
      const has = $(`.feedback [data-for="${band}"]`, answers) ? band : 'other';
      rec = { answer: Number(v), band: has, correct: band === 'exact' };
    }
    msg.textContent = '';
    rec.at = Date.now();
    const st = update((s) => {
      const prev = s.commits[key];
      rec.first = prev?.first || { answer: rec.answer, correct: rec.correct, at: rec.at };
      rec.attempts = (prev?.attempts || 0) + 1;
      s.commits[key] = rec;
      s.confidence[key] = Number(c.value);
    });
    show(st.commits[key] || rec, Number(c.value), true);
  });
  again.addEventListener('click', () => {
    result.hidden = true;
    again.hidden = true;
    hide();
    form.hidden = false;
    form.reset();
    (form.querySelector('input') || form).focus();
  });
  const st = load();
  if (st.commits[key]) show(st.commits[key], st.confidence[key] || '?', false);
}

/* ---------------- hints, exercises, lesson done ---------------- */

function verdictOk(v) { return /^(pass|passed|goal met|met|ok|expected)/i.test(String(v || '')); }
function latestImport(st, id) {
  let best = null;
  for (const imp of st.imports) for (const r of imp.results || []) if (r.id === id && (!best || String(r.at) > String(best.at))) best = r;
  return best;
}

function initPractice() {
  $$('details.hint').forEach((d) => d.addEventListener('toggle', () => {
    if (!d.open) return;
    const ex = d.dataset.ex, lv = Number(d.dataset.level);
    update((s) => {
      const rec = s.hints[ex] || { levels: [] };
      if (!rec.levels.includes(lv)) rec.levels.push(lv);
      rec.at = Date.now();
      s.hints[ex] = rec;
    });
  }));
  const st = load();
  $$('[data-status-for]').forEach((p) => {
    const id = p.dataset.statusFor;
    const imp = latestImport(st, id);
    if (imp) {
      const ok = verdictOk(imp.verdict);
      p.replaceChildren(h('span', { class: ok ? 'st-pass' : 'st-fail' }, h('span', { 'aria-hidden': 'true', text: ok ? '✓ ' : '✗ ' }), ok ? 'Passed' : `Not yet: ${imp.verdict}`),
        h('span', { class: 'muted', text: ` · imported from ./tla progress${imp.at ? `, ${String(imp.at).slice(0, 10)}` : ''}` }));
      return;
    }
    const cb = h('input', { type: 'checkbox' });
    cb.checked = !!st.exercises[id]?.self;
    cb.addEventListener('change', () => update((s) => { s.exercises[id] = { self: cb.checked, at: Date.now() }; }));
    p.replaceChildren(h('label', {}, cb, 'I finished this ', h('span', { class: 'muted', text: '(self-reported)' })));
  });
  const btn = $('.mark-done');
  if (btn) {
    const id = btn.dataset.lesson;
    const stateEl = $('.done-state');
    const paint = () => {
      const done = !!load().lessons[id]?.done;
      btn.textContent = done ? 'Mark as not done' : 'Mark lesson done';
      btn.classList.toggle('primary', !done);
      stateEl.textContent = done ? '✓ Done' : '';
    };
    btn.hidden = false;
    btn.addEventListener('click', () => {
      update((s) => { const r = s.lessons[id] || {}; r.done = !r.done; r.at = Date.now(); s.lessons[id] = r; });
      paint();
      announce(load().lessons[id]?.done ? 'Lesson marked done' : 'Lesson marked not done');
    });
    paint();
  }
  const art = $('article.lesson');
  if (art) update((s) => { const r = s.lessons[art.dataset.lesson] || {}; r.seen = Date.now(); s.lessons[art.dataset.lesson] = r; });
}

/* ---------------- spaced review ---------------- */

function rate(id, how) {
  return update((s) => {
    const r = s.review[id] || { box: 0 };
    r.box = how === 'got' ? Math.min((r.box ?? 0) + (r.seen ? 1 : 0), 3) : how === 'missed' ? 0 : (r.box ?? 0);
    r.seen = (r.seen || 0) + 1;
    r.due = today() + BOXES[r.box];
    r.last = how;
    s.review[id] = r;
  }).review[id];
}

function rateButtons(id, after) {
  const row = h('div', { class: 'rate', role: 'group', 'aria-label': 'How did you do?' });
  for (const [k, label] of [['got', 'Got it'], ['partly', 'Partly'], ['missed', 'Missed']]) {
    row.append(h('button', { type: 'button', class: 'btn', text: label, onclick: () => {
      const r = rate(id, k);
      row.replaceChildren(h('span', { class: 'muted', text: `Back in ${BOXES[r.box]} day${BOXES[r.box] > 1 ? 's' : ''}.` }));
      announce(`Rated ${label}. This card comes back in ${BOXES[r.box]} days.`);
      if (after) after();
    } }));
  }
  return row;
}

function cardEl(c) {
  const det = h('details', { class: 'card-a' }, h('summary', { text: 'Show answer' }), h('p', {}, fragment(c.a)));
  const art = h('article', { class: 'card', 'data-card': c.id },
    h('p', { class: 'card-k' }, h('span', { class: 'lid', text: c.id }), ' from ', h('a', { href: c.href, text: c.title })),
    h('p', { class: 'card-q' }, fragment(c.q)), det);
  return art;
}

function enhanceCard(art) {
  const det = $('details.card-a', art);
  const id = art.dataset.card;
  if (!det || $('.rate', art)) return;
  const row = rateButtons(id);
  row.hidden = true;
  art.append(row);
  det.addEventListener('toggle', () => { if (det.open) row.hidden = false; });
}

async function initRecall() {
  const box = $('.recall');
  if (!box) return;
  const lesson = $('article.lesson')?.dataset.lesson;
  try {
    const [cards, course] = await Promise.all([getJson(`${BASE}assets/data/cards.json`), getJson(`${BASE}assets/data/course.json`)]);
    const st = load();
    const order = course.lessons.map((l) => l.id);
    const here = order.indexOf(lesson);
    const own = (c) => c.lesson !== lesson;
    let pick = cards.filter((c) => own(c) && st.review[c.id] && st.review[c.id].due <= today()).sort((a, b) => st.review[a.id].due - st.review[b.id].due);
    if (!pick.length && here > 0) {
      // Fallback: cards from 1, 3 and 7+ lessons back.
      const back = [1, 3, 7].map((d) => order[here - d]).filter(Boolean);
      const far = order.slice(0, Math.max(0, here - 7));
      pick = [...back.flatMap((id) => cards.filter((c) => c.lesson === id).slice(0, 1)), ...cards.filter((c) => far.includes(c.lesson))];
    }
    pick = pick.slice(0, 3);
    if (pick.length) box.replaceChildren(...pick.map(cardEl));
  } catch { /* keep the author's fallback cards */ }
  $$('.card', box).forEach(enhanceCard);
}

async function initReviewApp() {
  const app = $('#review-app');
  if (!app) return;
  $$('.cards-all .card').forEach(enhanceCard);
  let cards;
  try { cards = await getJson(app.dataset.cards); } catch { return; }
  const next = () => {
    const st = load();
    const doneLessons = new Set(Object.entries(st.lessons).filter(([, r]) => r.done).map(([id]) => id));
    const due = cards.filter((c) => (st.review[c.id] ? st.review[c.id].due <= today() : doneLessons.has(c.lesson)));
    if (!due.length) {
      app.replaceChildren(h('p', { text: 'Nothing is due today.' }), h('p', { class: 'muted', text: 'Cards from lessons you mark done join the queue.' }));
      return;
    }
    const c = due[0];
    const el = cardEl(c);
    const det = $('details', el);
    const row = rateButtons(c.id, () => setTimeout(next, 700));
    row.hidden = true;
    det.addEventListener('toggle', () => { if (det.open) row.hidden = false; });
    el.append(row);
    app.replaceChildren(h('p', { class: 'muted', text: `${due.length} card${due.length > 1 ? 's' : ''} due today.` }), el);
  };
  next();
}

/* ---------------- course map and chapter pages ---------------- */

async function initMap() {
  const st = load();
  $$('[data-done-for]').forEach((el) => {
    if (st.lessons[el.dataset.doneFor]?.done) el.replaceChildren(h('span', { 'aria-hidden': 'true', text: '✓' }), h('span', { class: 'vh', text: 'done' }));
  });
  $$('li.ch[data-lessons]').forEach((li) => {
    const ids = li.dataset.lessons.split(' ').filter(Boolean);
    const n = ids.filter((id) => st.lessons[id]?.done).length;
    const p = $('[data-prog]', li);
    if (p && n) p.textContent = `${n} of ${ids.length} done`;
  });
  const res = $('[data-resume] .resume-line');
  if (!res) return;
  let course;
  try { course = await getJson(`${BASE}assets/data/course.json`); } catch { return; }
  const seen = course.lessons.filter((l) => st.lessons[l.id]?.seen).sort((a, b) => st.lessons[b.id].seen - st.lessons[a.id].seen);
  let target = seen.find((l) => !st.lessons[l.id]?.done);
  let verb = 'Pick up where you left off:';
  if (!target && seen.length) {
    const k = course.lessons.findIndex((l) => l.id === seen[0].id);
    target = course.lessons.slice(k + 1).find((l) => !st.lessons[l.id]?.done);
    verb = 'Next up:';
  }
  if (target) res.replaceChildren(`${verb} `, h('a', { href: target.href }, h('span', { class: 'lid', text: target.id }), target.title));
}

/* ---------------- progress page ---------------- */

function wilson(k, n, z = 1.645) {
  if (!n) return [0, 0];
  const p = k / n, d = 1 + z * z / n;
  const c = (p + z * z / (2 * n)) / d, m = (z * Math.sqrt(p * (1 - p) / n + z * z / (4 * n * n))) / d;
  return [Math.max(0, c - m), Math.min(1, c + m)];
}
const pct = (x) => `${Math.round(x * 100 / 5) * 5} %`;

async function initProgress() {
  const app = $('#progress-app');
  if (!app) return;
  let course;
  try { course = await getJson(app.dataset.course); } catch { course = { lessons: [], chapters: [], exercises: [] }; }
  const render = () => {
    const st = load();
    const L = course.lessons;
    const done = L.filter((l) => st.lessons[l.id]?.done).length;
    const keys = Object.keys(st.commits);
    const firstRight = keys.filter((k) => st.commits[k].first?.correct).length;
    const probes = keys.filter((k) => /^CP\d/i.test(k));
    const probeRight = probes.filter((k) => st.commits[k].correct).length;
    const third = new Set(L.slice(Math.floor(L.length * 2 / 3)).map((l) => l.id));
    const calRows = [60, 75, 90].map((c) => {
      const ks = keys.filter((k) => third.has(k.split(':')[0]) && Number(st.confidence[k]) === c);
      const right = ks.filter((k) => st.commits[k].first?.correct).length;
      if (!ks.length) return null;
      const [lo, hi] = wilson(right, ks.length);
      return h('li', {}, h('span', { class: 'g', 'aria-hidden': 'true', text: '·' }), `${right} of ${ks.length} at ${c} %, likely ${pct(lo)}–${pct(hi)}`);
    }).filter(Boolean);
    const passed = (re) => st.imports.flatMap((i) => i.results || []).filter((r) => re.test(r.id) && verdictOk(r.verdict));
    const gates = new Set(passed(/^\d\d-gate(-twin)?$/).map((r) => r.id.slice(0, 2)));
    const noHelp = new Set(passed(/^\d\d-gate(-twin)?$/).filter((r) => !(st.hints[r.id]?.levels || []).includes(3)).map((r) => r.id.slice(0, 2)));
    const cps = new Set(passed(/^CP\d(-twin)?$/i).map((r) => r.id.slice(0, 3).toUpperCase()));
    const drills = new Set(passed(/^D[12](-twin)?$/).map((r) => r.id.slice(0, 2)));
    const caps = new Set(passed(/^capstone-(job-queue-with-leases|sharded-kv|agent-orchestrator)$/).map((r) => r.id));
    const item = (ok, text) => h('li', { class: ok ? 'ok' : '' }, h('span', { class: 'g', 'aria-hidden': 'true', text: ok ? '✓' : '○' }), h('span', {}, text, h('span', { class: 'vh', text: ok ? ' (met)' : ' (not yet)' })));
    const exIds = course.exercises.map((e) => e.id);
    const imported = exIds.filter((id) => latestImport(st, id) && verdictOk(latestImport(st, id).verdict)).length;
    const self = exIds.filter((id) => st.exercises[id]?.self && !latestImport(st, id)).length;
    const hintsL3 = Object.values(st.hints).filter((r) => (r.levels || []).includes(3)).length;
    const stat = (label, value, note) => h('div', {}, h('span', { class: 'lbl', text: label }), h('b', { text: value }), note ? h('span', { class: 'muted small', text: note }) : null);
    const meter = (k, n) => { const m = h('span', { class: 'meter', 'aria-hidden': 'true' }, h('i')); m.firstChild.style.width = `${n ? (100 * k) / n : 0}%`; return m; };
    app.replaceChildren(
      h('div', { class: 'pgrid' },
        stat('Lessons done', `${done} of ${L.length}`),
        stat('Predictions', String(keys.length), keys.length ? `${firstRight} right on the first attempt` : 'none yet'),
        stat('Transfer probes', probes.length ? `${probeRight} of ${probes.length}` : '—', 'checkpoint probes, next to first-attempt accuracy'),
        stat('Exercises', `${imported + self}`, `${imported} imported from ./tla progress, ${self} self-reported`)),
      meter(done, L.length),
      h('h3', { text: 'Mastery, measurably' }),
      h('ul', { class: 'checklist' },
        item(gates.size >= 14 && noHelp.size >= 14, `All 14 chapter gates passed (${gates.size} so far), each once, primary or twin, without opening its level-3 hint here (${noHelp.size} of 14)`),
        item(cps.size >= 4, `Checkpoint specs CP1–CP4 graded, primary or twin, including the timed CP4 (${cps.size} of 4); mark the other parts of each checkpoint yourself`),
        item(caps.size >= 1, `A capstone graded by ./tla check --capstone (${caps.size} passed); mark its write-up yourself against its RUBRIC.md`),
        item(drills.size >= 2, `Two timed mastery drills passed, primary or twin (${drills.size} of 2)`)),
      h('p', { class: 'muted small', text: `Gates, checkpoint specs, capstones and drills count only when imported from ./tla progress. Hints are an honour system, and only hints opened on these pages are seen: ${hintsL3} exercise${hintsL3 === 1 ? '' : 's'} or gate${hintsL3 === 1 ? '' : 's'} with a level-3 hint opened; a gate passed after that is "passed with help".` }),
      h('h3', { text: 'Calibration' }),
      calRows.length ? h('ul', { class: 'checklist' }, calRows) : h('p', { class: 'muted', text: 'Calibration appears once you commit predictions in the final third of the course. It is shown, never gated.' }),
      h('h3', { text: 'Imports' }),
      st.imports.length ? h('ul', { class: 'checklist' }, st.imports.map((i) => h('li', {}, h('span', { class: 'g', 'aria-hidden': 'true', text: '↧' }), `${(i.results || []).length} results · jar ${i.jar || '?'} · ${fmtDate(i.importedAt)}`)))
        : h('p', { class: 'muted', text: 'Run ./tla progress in the course repository and paste its line below to record verified results.' }));
  };
  render();
  const tools = $('.data-tools');
  if (!tools) return;
  tools.hidden = false;
  const msg = $('.data-msg', tools);
  const ingest = (text) => {
    let j;
    try { j = JSON.parse(String(text).trim()); } catch { msg.textContent = 'That is not valid JSON.'; return; }
    if (j && j.v === 1 && Array.isArray(j.results)) {
      const clean = j.results.filter((r) => r && typeof r.id === 'string').map((r) => ({ id: r.id.slice(0, 40), verdict: String(r.verdict || '').slice(0, 80), at: String(r.at || '').slice(0, 40) }));
      update((s) => { s.imports.push({ v: 1, jar: String(j.jar || '').slice(0, 16), results: clean, importedAt: Date.now() }); });
      msg.textContent = `Imported ${clean.length} results.`;
    } else if (j && typeof j === 'object' && ('lessons' in j || 'commits' in j)) {
      if (!window.confirm('Replace the progress stored in this browser with the imported file?')) return;
      try { localStorage.setItem(KEY, JSON.stringify(j)); } catch { msg.textContent = 'Storage is blocked in this browser.'; return; }
      msg.textContent = 'Progress replaced from the file.';
    } else { msg.textContent = 'Not a ./tla progress line or an exported progress file.'; return; }
    render();
  };
  tools.addEventListener('click', (e) => {
    const a = e.target.closest('[data-action]')?.dataset.action;
    if (a === 'export') {
      const blob = new Blob([JSON.stringify(load(), null, 2)], { type: 'application/json' });
      const link = h('a', { href: URL.createObjectURL(blob), download: 'tla-plus-progress.json' });
      document.body.append(link);
      link.click();
      setTimeout(() => { URL.revokeObjectURL(link.href); link.remove(); }, 1000);
      msg.textContent = 'Exported tla-plus-progress.json.';
    } else if (a === 'import') ingest($('#import-text').value);
    else if (a === 'erase') {
      if (!window.confirm('Erase this course’s progress from this browser? Other courses are not affected.')) return;
      try { localStorage.removeItem(KEY); } catch { /* blocked */ }
      applyTheme('auto');
      applySymbols('ascii');
      msg.textContent = 'Erased.';
      render();
    }
  });
  const file = $('input[data-action="import-file"]', tools);
  file?.addEventListener('change', async () => {
    const f = file.files?.[0];
    if (!f) return;
    if (f.size > 1024 * 1024) { msg.textContent = 'That file is larger than 1 MB.'; return; }
    ingest(await f.text());
    file.value = '';
  });
}

/* ---------------- boot ---------------- */

function boot() {
  initPrefs();
  initCopy();
  $$('.commit[data-commit]').forEach(initCommit);
  initPractice();
  initRecall();
  initReviewApp();
  initMap();
  initProgress();
  if ($('.lab[data-src]')) import('./labs/runtime.js').then((m) => m.init()).catch(() => {});
}
if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', boot); else boot();
