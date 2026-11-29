// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Keyboard paths of the labs (AUTHORING §9.6: arrows walk, Enter acts, "/" searches), driven in
// headless Chrome against the built site under its real headers (site/serve.mjs). No browser
// package: the DevTools protocol over Node's built-in WebSocket, as scripts/ci/a11y/run-axe.mjs
// does. Needs `node site/build.mjs` first; skips when there is no dist/ or no Chrome.
// Keys are real key events (Input.dispatchKeyEvent), so a handler that is missing, attached to
// the wrong element, or swallows "/" in a text field fails here.
//
// LAB_KEYS_SHOTS=<folder> also saves a screenshot of each lab after its keyboard run.

import { test, before, after } from 'node:test';
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const REPO = resolve(HERE, '..', '..');
const DIST = join(REPO, 'dist');
const BASE = '/learn/tla-plus/';
const CHROME = [process.env.CHROME_PATH, '/usr/bin/google-chrome', '/usr/bin/google-chrome-stable', '/usr/bin/chromium', '/usr/bin/chromium-browser'].filter(Boolean).find(existsSync);
const SHOTS = process.env.LAB_KEYS_SHOTS ? resolve(process.env.LAB_KEYS_SHOTS) : '';
const skip = !existsSync(join(DIST, 'learn/tla-plus/index.html')) ? 'no built site (run node site/build.mjs)'
  : !CHROME ? 'no Chrome or Chromium found (set CHROME_PATH)'
  : typeof WebSocket !== 'function' ? 'this Node has no global WebSocket' : false;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const fx = (n) => readFileSync(join(HERE, 'fixtures', 'labs', `${n}.json`), 'utf8');

/* ---------- server, browser, one page ---------- */
let server, chrome, profile, ws, origin, session;
let nextId = 1;
const pending = new Map();
const errors = [];

function send(method, params = {}, sessionId = session) {
  const id = nextId++;
  ws.send(JSON.stringify({ id, method, params, ...(sessionId ? { sessionId } : {}) }));
  return new Promise((res, rej) => pending.set(id, { res, rej, method }));
}

async function launch(noSandbox) {
  profile = join(REPO, '.tla-out', 'scratch', `lab-keys-${process.pid}-${noSandbox ? 'ns' : 'sb'}`);
  mkdirSync(profile, { recursive: true });
  const flags = ['--headless=new', '--remote-debugging-port=0', `--user-data-dir=${profile}`, '--no-first-run', '--no-default-browser-check',
    '--disable-gpu', '--disable-extensions', '--disable-background-networking', '--disable-sync', '--disable-component-update',
    '--disable-default-apps', '--mute-audio', '--window-size=1280,900'];
  if (noSandbox) flags.push('--no-sandbox');
  chrome = spawn(CHROME, [...flags, 'about:blank'], { stdio: 'ignore' });
  let exited = false;
  chrome.on('exit', () => { exited = true; });
  const portFile = join(profile, 'DevToolsActivePort');
  for (let k = 0; k < 100 && !exited; k++) {
    if (existsSync(portFile)) {
      const [port, path] = readFileSync(portFile, 'utf8').trim().split('\n');
      if (port && path) return `ws://127.0.0.1:${port}${path}`;
    }
    await sleep(100);
  }
  chrome.kill();
  rmSync(profile, { recursive: true, force: true });
  return null;
}

before(async () => {
  if (skip) return;
  const port = 20000 + (process.pid % 20000);
  origin = `http://127.0.0.1:${port}`;
  server = spawn(process.execPath, [join(REPO, 'site/serve.mjs'), '--dir', DIST, '--port', String(port), '--host', '127.0.0.1'], { stdio: 'ignore' });
  for (let k = 0; k < 100; k++) { try { if ((await fetch(`${origin}${BASE}`)).ok) break; } catch { /* not up yet */ } await sleep(100); }
  const url = (await launch(false)) || (await launch(true));
  assert.ok(url, 'Chrome started with remote debugging');
  ws = new WebSocket(url);
  await new Promise((res, rej) => { ws.onopen = res; ws.onerror = rej; });
  ws.onmessage = (m) => {
    const msg = JSON.parse(m.data);
    if (msg.id && pending.has(msg.id)) {
      const p = pending.get(msg.id);
      pending.delete(msg.id);
      if (msg.error) p.rej(new Error(`${p.method}: ${msg.error.message}`)); else p.res(msg.result);
    } else if (msg.method === 'Runtime.exceptionThrown') errors.push(msg.params.exceptionDetails.exception?.description || msg.params.exceptionDetails.text);
    else if (msg.method === 'Log.entryAdded' && msg.params.entry.level === 'error') errors.push(msg.params.entry.text);
  };
  const { targetId } = await send('Target.createTarget', { url: 'about:blank' }, null);
  ({ sessionId: session } = await send('Target.attachToTarget', { targetId, flatten: true }, null));
  await send('Runtime.enable');
  await send('Log.enable');
  await send('Page.enable');
});

after(async () => {
  server?.kill();
  if (chrome && chrome.exitCode === null && chrome.signalCode === null) {
    const gone = new Promise((r) => chrome.once('exit', r));
    // Browser.close lets Chrome and its helpers finish writing the profile before it goes.
    await Promise.race([send('Browser.close', {}, null).catch(() => {}), sleep(2000)]);
    if (!(await Promise.race([gone.then(() => true), sleep(5000).then(() => false)]))) chrome.kill('SIGKILL');
  }
  try { ws?.close(); } catch { /* closed */ }
  for (let k = 0; profile && k < 50; k++) {
    try { rmSync(profile, { recursive: true, force: true }); break; } catch { await sleep(100); }
  }
});

async function js(expression) {
  const r = await send('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true });
  if (r.exceptionDetails) throw new Error(`page: ${r.exceptionDetails.exception?.description || r.exceptionDetails.text}`);
  return r.result.value;
}

async function open(path) {
  errors.length = 0;
  await send('Page.navigate', { url: `${origin}${path}` });
  for (let k = 0; k < 100; k++) { if (await js('document.readyState === "complete"').catch(() => false)) return; await sleep(50); }
  throw new Error(`${path} did not load`);
}

/** Wait until the lab in `sel` has replaced its static view. */
async function mounted(sel) {
  const ok = await js(`(async () => { const f = document.querySelector(${JSON.stringify(sel)}); if (!f) return false; f.scrollIntoView();
    for (let i = 0; i < 200; i++) { if (f.querySelector('.lab-live')) return true; await new Promise((r) => setTimeout(r, 25)); } return false; })()`);
  assert.ok(ok, `${sel} mounted its interactive view`);
}

const KEYS = {
  '/': { code: 'Slash', vk: 191, text: '/' }, Enter: { code: 'Enter', vk: 13, text: '\r' }, ' ': { code: 'Space', vk: 32, text: ' ' },
  Escape: { code: 'Escape', vk: 27 }, ArrowLeft: { code: 'ArrowLeft', vk: 37 }, ArrowUp: { code: 'ArrowUp', vk: 38 },
  ArrowRight: { code: 'ArrowRight', vk: 39 }, ArrowDown: { code: 'ArrowDown', vk: 40 }, Home: { code: 'Home', vk: 36 }, End: { code: 'End', vk: 35 },
};
async function press(key, { shift = false } = {}) {
  const k = KEYS[key];
  const base = { key, code: k.code, windowsVirtualKeyCode: k.vk, nativeVirtualKeyCode: k.vk, modifiers: shift ? 8 : 0 };
  await send('Input.dispatchKeyEvent', { type: k.text ? 'keyDown' : 'rawKeyDown', ...base, ...(k.text ? { text: k.text, unmodifiedText: k.text } : {}) });
  await send('Input.dispatchKeyEvent', { type: 'keyUp', ...base });
  await sleep(30);
}
const type = async (text) => { await send('Input.insertText', { text }); await sleep(30); };
const focus = (sel) => js(`(() => { const e = document.querySelector(${JSON.stringify(sel)}); if (!e) return false; e.focus(); return document.activeElement === e; })()`);
const active = () => js(`(() => { const a = document.activeElement; return { tag: a.tagName, id: a.id, cls: a.className && String(a.className), row: a.dataset.row || '', i: a.dataset.i ?? '', text: a.textContent.trim().slice(0, 200), value: a.value ?? '' }; })()`);
const visible = (sel) => js(`[...document.querySelectorAll(${JSON.stringify(sel)})].filter((e) => e.getClientRects().length > 0).length`);
const status = (fig) => js(`document.querySelector(${JSON.stringify(`${fig} .lab-status`)}).textContent`);
/** Screenshot the lab (with LAB_KEYS_SHOTS) at desktop width, then check it at phone width: no horizontal page scroll. */
async function shot(name, sel) {
  const grab = async (suffix) => {
    if (!SHOTS) return;
    mkdirSync(SHOTS, { recursive: true });
    const r = await js(`(() => { const e = document.querySelector(${JSON.stringify(sel)}); const b = e.getBoundingClientRect(); return { x: b.left + scrollX, y: b.top + scrollY, width: b.width, height: Math.min(b.height, 4000) }; })()`);
    const { data } = await send('Page.captureScreenshot', { format: 'png', captureBeyondViewport: true, clip: { ...r, scale: 1 } });
    writeFileSync(join(SHOTS, `${name}${suffix}.png`), Buffer.from(data, 'base64'));
  };
  await grab('');
  await send('Emulation.setDeviceMetricsOverride', { width: 390, height: 844, deviceScaleFactor: 1, mobile: true });
  await sleep(150);
  const wide = await js('document.scrollingElement.scrollWidth - innerWidth');
  await grab('-390');
  await send('Emulation.clearDeviceMetricsOverride');
  assert.ok(wide <= 0, `${name}: no horizontal page scroll at 390 px (${wide} px too wide)`);
}
const noErrors = (what) => assert.deepEqual(errors.filter((e) => !/favicon/.test(e)), [], `${what}: no script errors or CSP reports`);

/** The first built page that carries lab `lab`. */
function pageWith(lab) {
  const hit = (dir) => {
    for (const f of readdirSync(dir).sort()) {
      const p = join(dir, f);
      if (f === 'index.html') { if (readFileSync(p, 'utf8').includes(`data-lab="${lab}"`)) return p; } else if (!f.includes('.')) { const r = hit(p); if (r) return r; }
    }
    return null;
  };
  const p = hit(join(DIST, 'learn/tla-plus'));
  assert.ok(p, `some built page carries a ${lab} lab`);
  return `/${p.slice(DIST.length + 1).replace(/\\/g, '/').replace(/index\.html$/, '')}`;
}

/** Mount `module` on a fresh figure at the end of the current page, with `runs` served in place of fetch. */
async function inject(module, id, runs, mode) {
  await js(`(async () => {
    const runs = ${JSON.stringify(runs)};
    const urls = runs.map((_, k) => '${BASE}__lab-keys__/${id}-' + k + '.json');
    const real = window.fetch.bind(window);
    window.fetch = (u, o) => { const k = urls.indexOf(String(u)); return k >= 0 ? Promise.resolve(new Response(JSON.stringify(runs[k]), { status: 200, headers: { 'content-type': 'application/json' } })) : real(u, o); };
    const fig = document.createElement('figure');
    fig.className = 'lab'; fig.id = '${id}';
    if (urls.length > 1) fig.dataset.variants = urls.join(' ');
    ${mode ? `fig.dataset.mode = '${mode}';` : ''}
    const st = document.createElement('div'); st.className = 'lab-static';
    const live = document.createElement('p'); live.className = 'lab-status'; live.setAttribute('aria-live', 'polite');
    fig.append(st, live);
    document.querySelector('main').append(fig);
    const { api } = await import('${BASE}assets/labs/runtime.js');
    const m = await import('${BASE}assets/labs/${module}.js');
    await m.mount(fig, runs[0], api);
    fig.scrollIntoView();
    return !!fig.querySelector('.lab-live');
  })()`);
}

/* ---------- the runtime's "/" guard ---------- */
test('runtime: "/" is left alone in text fields and taken everywhere else', { skip }, async () => {
  const { typing } = await import(join(DIST, 'learn/tla-plus/assets/labs/runtime.js'));
  for (const t of [{ tagName: 'INPUT', type: 'text' }, { tagName: 'INPUT', type: 'search' }, { tagName: 'INPUT', type: 'number' }, { tagName: 'INPUT' }, { tagName: 'TEXTAREA' }, { tagName: 'SELECT' }, { tagName: 'DIV', isContentEditable: true }]) assert.equal(typing(t), true, JSON.stringify(t));
  for (const t of [{ tagName: 'BUTTON' }, { tagName: 'LI' }, { tagName: 'INPUT', type: 'checkbox' }, { tagName: 'INPUT', type: 'radio' }, { tagName: 'INPUT', type: 'range' }, null]) assert.equal(typing(t), false, JSON.stringify(t));
});

/* ---------- Lasso ---------- */
test('lasso: arrows walk the toggles, Space paints, "/" finds by value, text fields keep "/"', { skip }, async () => {
  await open(pageWith('lasso'));
  const fig = 'figure[data-lab="lasso"]';
  await mounted(fig);
  assert.ok(await focus(`${fig} .ls-t[tabindex="0"]`), 'one toggle is in the tab order');
  let a = await active();
  assert.deepEqual([a.row, a.i], ['p', '0']);
  await press('ArrowRight'); await press('ArrowDown');
  a = await active();
  assert.deepEqual([a.row, a.i], ['q', '1'], 'Right then Down lands on Q in state 2');
  await press(' ');
  assert.match(await status(fig), /^Q is now true in state 2\./);
  await press('End'); a = await active();
  assert.equal(a.row, 'q'); assert.ok(Number(a.i) > 1, 'End goes to the last state');
  await press('/');
  a = await active();
  assert.match(a.id, /-path$/, '"/" from a toggle focuses "Where" (find TLC’s states by a value)');
  assert.ok(await focus(`${fig} input.ls-name`));
  await press('/');
  a = await active();
  assert.equal(a.tag, 'INPUT'); assert.deepEqual([...a.value].sort(), ['/', 'P'], '"/" types into a text field');
  // An example lasso has no TLC values: "/" goes to the lasso picker.
  // Leaving a renamed field must not re-render the toggles under the focus (it once did, and
  // focus fell to the page).
  assert.ok(await focus(`${fig} .ls-t[tabindex="0"]`), 'a toggle takes focus after the name field changed');
  await js(`(() => { const s = document.querySelector('${fig} .ls-src'); s.value = [...s.options].find((o) => o.value.startsWith('fx:')).value; s.dispatchEvent(new Event('change')); })()`);
  assert.equal(await visible(`${fig} .ls-fill`), 0, '"Where" is hidden for an example lasso (it reads TLC’s values)');
  assert.ok(await focus(`${fig} .ls-t[tabindex="0"]`));
  await press('/');
  assert.match((await active()).cls, /ls-src/);
  await shot('lasso', fig);
  noErrors('lasso');
});

/* ---------- Scheduler ---------- */
test('scheduler: arrows walk the steps, "/" finds a step, Enter goes to the first match', { skip }, async () => {
  await open(pageWith('scheduler'));
  const fig = 'figure[data-lab="scheduler"]';
  await mounted(fig);
  const n = await js(`document.querySelectorAll('${fig} .sg-steps button').length`);
  assert.ok(n >= 3, 'some steps and a Stop button');
  assert.equal(await js(`[...document.querySelectorAll('${fig} .sg-steps button')].filter((b) => b.tabIndex === 0).length`), 1, 'one step button is in the tab order');
  assert.ok(await focus(`${fig} .sg-steps button[tabindex="0"]`));
  const first = (await active()).text;
  await press('ArrowDown');
  assert.notEqual((await active()).text, first, 'Down moves to the next step');
  await press('End');
  assert.match((await active()).cls, /sg-stop/, 'End reaches "Stop here"');
  await press('Home');
  assert.equal((await active()).text, first);
  await press('/');
  let a = await active();
  assert.match(a.id, /-find$/, '"/" focuses Find a step');
  const want = await js(`document.querySelector('${fig} .sg-step .sg-a').textContent`);
  await type(want);
  const shown = await js(`[...document.querySelectorAll('${fig} .sg-step')].filter((b) => b.getClientRects().length > 0).map((b) => b.textContent)`);
  assert.ok(shown.length >= 1 && shown.every((t) => t.includes(want)), 'only matching steps stay on screen');
  assert.match(await status(fig), /of \d+ steps? match/);
  await press('Enter');
  a = await active();
  assert.match(a.cls, /sg-step/); assert.ok(a.text.includes(want), 'Enter goes to the first matching step');
  await press('ArrowDown');
  const b = await js(`(() => { const x = document.activeElement; return { hidden: x.hidden, inList: !!x.closest('.sg-steps'), same: x.textContent.trim() === ${JSON.stringify('')} }; })()`);
  assert.ok(b.inList && !b.hidden && (await active()).text !== a.text, 'Down skips the steps Find hid');
  await focus(`${fig} .sg-find`);
  await press('Escape');
  assert.equal(await visible(`${fig} .sg-step`), await js(`document.querySelectorAll('${fig} .sg-step').length`), 'Escape lists every step again');
  // Take a step with the keyboard: Find clears for the new state.
  await focus(`${fig} .sg-steps button[tabindex="0"]`);
  await press('Enter');
  assert.match(await status(fig), /Now in state/);
  assert.equal(await js(`document.querySelector('${fig} .sg-find').value`), '');
  // Close the lasso by stopping: "/" says there is nothing to find.
  await js(`document.querySelector('${fig} .sg-stop').click()`);
  assert.equal(await visible(`${fig} .sg-findr`), 0, 'Find a step is hidden while the loop is closed');
  await focus(`${fig} .sg-judge`);
  await press('/');
  assert.match(await status(fig), /loop is closed/);
  await shot('scheduler', fig);
  noErrors('scheduler');
});

/* ---------- Filmstrip ---------- */
test('filmstrip: arrows walk frames and choices, "/" finds a value, Enter cycles matches', { skip }, async () => {
  await open(pageWith('filmstrip'));
  const fig = 'figure[data-lab="filmstrip"]';
  await mounted(fig);
  assert.ok(await focus(`${fig} .fs-frame[tabindex="0"]`));
  await press('ArrowRight');
  assert.match(await status(fig), /^Frame 2 of/);
  await press('/');
  assert.match((await active()).id, /-find$/, '"/" focuses Find');
  await type('frame 3');
  assert.equal(await js(`document.querySelectorAll('${fig} .fs-frame.hit').length`), 1);
  assert.match(await js(`document.querySelector('${fig} .fs-frame.hit').textContent`), /match/, 'a match is marked in words, not colour alone');
  await press('Enter');
  assert.match(await status(fig), /^Match 1 of 1\. Frame 3 of/);
  assert.match(await js(`document.querySelector('${fig} .fs-frame.cur').textContent`), /Frame 3/);
  await press('Escape');
  assert.equal(await js(`document.querySelectorAll('${fig} .fs-frame.hit').length`), 0);
  // Film your own behavior: arrows move between the next-step choices.
  await js(`[...document.querySelectorAll('${fig} .lab-ctl .btn')].find((b) => /Film your own/.test(b.textContent))?.click()`);
  assert.ok(await focus(`${fig} .fs-choice[tabindex="0"]`), 'one choice is in the tab order');
  const c0 = (await active()).text;
  await press('ArrowDown');
  assert.notEqual((await active()).text, c0, 'Down moves to the next choice');
  await press('Enter');
  assert.match(await status(fig), /^Frame 2 of 2/);
  await shot('filmstrip', fig);
  noErrors('filmstrip');
});

/* ---------- State space: count on the course page, the other modes on fixtures ---------- */
test('state-space count: arrows walk the chips, "/" finds, the total stays hidden until revealed', { skip }, async () => {
  await open(pageWith('state-space'));
  const fig = 'figure[data-lab="state-space"]';
  await mounted(fig);
  const total = await js(`document.querySelectorAll('${fig} .ss-chip').length`);
  assert.ok(await focus(`${fig} .ss-chip[tabindex="0"]`));
  const c0 = (await active()).text;
  await press('ArrowRight');
  assert.notEqual((await active()).text, c0);
  await press('/');
  assert.match((await active()).id, /-q-count$/);
  const q = await js(`document.querySelector('${fig} .ss-chip').getAttribute('title').split(', ')[0]`);
  await type(q);
  const n = await js(`document.querySelectorAll('${fig} .ss-chip').length`);
  assert.ok(n >= 1 && n < total, `Find "${q}" narrows ${total} chips to ${n}`);
  assert.equal(await status(fig), `${n} ${n === 1 ? 'state matches' : 'states match'}.`, 'no total before TLC’s count is shown');
  assert.match((await active()).id, /-q-count$/, 'focus stays in Find while typing');
  await press('Escape');
  assert.equal(await js(`document.querySelectorAll('${fig} .ss-chip').length`), total);
  await shot('state-space-count', fig);
  noErrors('state-space count');
});

test('state-space fold, induct and grow: "/" and the arrow keys in every mode', { skip }, async () => {
  await open(pageWith('state-space'));
  await inject('state-space', 'kfold', [JSON.parse(fx('state-space-MCTaskBoard')), JSON.parse(fx('state-space-MCTaskBoard.nosym'))]);
  const fold = '#kfold';
  await mounted(fold);
  const cards = await js(`document.querySelectorAll('${fold} .ss-fold').length`);
  assert.ok(await focus(`${fold} .ss-fold[tabindex="0"]`));
  await press('ArrowDown');
  assert.equal(await js(`document.activeElement === document.querySelectorAll('${fold} .ss-fold')[1]`), true, 'Down moves to the next card');
  await press('/');
  assert.match((await active()).id, /-q-fold$/);
  await type('state 1,');
  const after = await js(`document.querySelectorAll('${fold} .ss-fold').length`);
  assert.ok(after >= 1 && after <= cards, 'Find keeps the matching cards');
  assert.match(await status(fold), new RegExp(`^${after} of ${cards} cards? match`));

  await inject('state-space', 'kind', [JSON.parse(fx('state-space-MCPetersonInductive.induct'))]);
  const ind = '#kind';
  await mounted(ind);
  assert.ok(await focus(`${ind} .ss-row[tabindex="0"]`));
  await press('ArrowDown');
  assert.equal(await js(`document.activeElement === document.querySelectorAll('${ind} tbody .ss-row')[1]`), true, 'Down moves to the next state button');
  await press('/');
  assert.match((await active()).id, /-q-induct$/);
  await type('state 2');
  assert.match(await status(ind), /^\d+ of \d+ states match\./);
  await press('Escape');
  assert.equal(await status(ind), 'Find cleared.');

  await inject('state-space', 'kgrow', [JSON.parse(fx('state-space-TwoPhaseCommit.n2')), JSON.parse(fx('state-space-TwoPhaseCommit.n2.n3'))]);
  const grow = '#kgrow';
  await mounted(grow);
  assert.ok(await focus(`${grow} .seg button[aria-pressed="true"]`), 'Grow is the open mode');
  assert.equal((await active()).text, 'Grow');
  await press('/');
  assert.match(await status(grow), /nothing to search/, 'Grow says why "/" does nothing');
  await press('ArrowLeft');
  await shot('state-space-fold', fold);
  await shot('state-space-induct', ind);
  await shot('state-space-grow', grow);
  noErrors('state-space modes');
});
