#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// axe-core over every built page, in the light and the dark theme (AUTHORING §9.6, §10 site.yml).
//
//   (cd scripts/ci/a11y && npm ci --ignore-scripts)
//   node scripts/ci/a11y/run-axe.mjs [--dist dist] [--port 8792] [--chrome /usr/bin/google-chrome]
//
// No browser-automation package: the script starts site/serve.mjs (so the real CSP is in force),
// starts headless Chrome, and speaks the DevTools protocol over Node's built-in WebSocket. axe is
// injected with Runtime.evaluate, which DevTools runs outside the page's CSP; the page itself is
// served with the production headers. axe-core is the only dependency, pinned with an integrity
// hash in package-lock.json. Rules: WCAG 2.0/2.1/2.2 A and AA tags; any violation fails.
//
// If Chrome cannot start with its sandbox (some CI kernels restrict user namespaces), the script
// retries once with --no-sandbox and says so. It only ever loads the course's own local pages.

import { spawn } from 'node:child_process';
import { existsSync, mkdtempSync, readFileSync, readdirSync, rmSync, statSync } from 'node:fs';
import { dirname, join, relative, resolve } from 'node:path';
import { tmpdir } from 'node:os';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const ROOT = resolve(HERE, '..', '..', '..');
const argv = process.argv.slice(2);
const opt = (n, d) => { const k = argv.indexOf(`--${n}`); return k >= 0 ? argv[k + 1] : d; };
const DIST = resolve(ROOT, opt('dist', 'dist'));
const PORT = Number(opt('port', '8792'));
const CHROME = opt('chrome', process.env.CHROME_PATH || ['/usr/bin/google-chrome', '/usr/bin/google-chrome-stable', '/usr/bin/chromium', '/usr/bin/chromium-browser'].find(existsSync));
const AXE = process.env.AXE_PATH || join(HERE, 'node_modules/axe-core/axe.min.js');
const TAGS = ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa'];
const THEMES = ['light', 'dark'];
const BASE = '/learn/tla-plus/';

if (!existsSync(join(DIST, 'learn/tla-plus'))) die(`no built site in ${DIST}; run node site/build.mjs first`);
if (!existsSync(AXE)) die(`axe-core not found at ${AXE}; run npm ci --ignore-scripts in scripts/ci/a11y`);
if (!CHROME) die('no Chrome or Chromium found; pass --chrome');
const axeSource = readFileSync(AXE, 'utf8');

function die(msg) { console.error(`a11y: ${msg}`); process.exit(2); }
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

/* ---------- pages ---------- */
const walk = (d) => readdirSync(d).flatMap((n) => { const p = join(d, n); return statSync(p).isDirectory() ? walk(p) : [p]; });
const pages = walk(join(DIST, 'learn/tla-plus')).filter((p) => p.endsWith('.html')).map((p) => {
  const r = relative(DIST, p).replace(/\\/g, '/');
  return '/' + r.replace(/index\.html$/, '');
}).sort();

/* ---------- server and browser ---------- */
const server = spawn(process.execPath, [join(ROOT, 'site/serve.mjs'), '--dir', DIST, '--port', String(PORT), '--host', '127.0.0.1'], { stdio: 'ignore' });

async function launch(noSandbox) {
  const profile = mkdtempSync(join(tmpdir(), 'a11y-chrome-'));
  const flags = ['--headless=new', '--remote-debugging-port=0', `--user-data-dir=${profile}`, '--no-first-run', '--no-default-browser-check',
    '--disable-gpu', '--disable-extensions', '--disable-background-networking', '--disable-sync', '--disable-component-update',
    '--disable-default-apps', '--mute-audio', '--window-size=1280,900'];
  if (noSandbox) flags.push('--no-sandbox');
  const proc = spawn(CHROME, [...flags, 'about:blank'], { stdio: 'ignore' });
  let exited = false;
  proc.on('exit', () => { exited = true; });
  const portFile = join(profile, 'DevToolsActivePort');
  for (let k = 0; k < 100 && !exited; k++) {
    if (existsSync(portFile)) {
      const [port, path] = readFileSync(portFile, 'utf8').trim().split('\n');
      if (port && path) return { proc, profile, ws: `ws://127.0.0.1:${port}${path}` };
    }
    await sleep(100);
  }
  proc.kill();
  rmSync(profile, { recursive: true, force: true });
  return null;
}

const cleanup = [];
const shutdown = () => { for (const fn of cleanup.splice(0)) { try { fn(); } catch { /* already gone */ } } };
process.on('exit', shutdown);
process.on('uncaughtException', (e) => { console.error(`a11y: ${e.message}`); shutdown(); process.exit(2); });
process.on('unhandledRejection', (e) => { console.error(`a11y: ${e && e.message}`); shutdown(); process.exit(2); });
cleanup.push(() => server.kill());

let browser = await launch(false);
if (!browser) {
  console.log('a11y: Chrome did not start with its sandbox; retrying with --no-sandbox (local pages only)');
  browser = await launch(true);
}
if (!browser) die(`could not start ${CHROME}`);
cleanup.push(() => browser.proc.kill(), () => rmSync(browser.profile, { recursive: true, force: true }));

/* ---------- a minimal DevTools protocol client ---------- */
const sock = new WebSocket(browser.ws);
await new Promise((res, rej) => { sock.onopen = res; sock.onerror = () => rej(new Error('cannot connect to Chrome')); });
let nextId = 1;
const pending = new Map();
const waiters = [];
sock.onmessage = (ev) => {
  const msg = JSON.parse(ev.data);
  if (msg.id && pending.has(msg.id)) {
    const { res, rej } = pending.get(msg.id);
    pending.delete(msg.id);
    if (msg.error) rej(new Error(`${msg.error.message} ${msg.error.data || ''}`)); else res(msg.result);
  } else if (msg.method) {
    for (const w of [...waiters]) if (w.method === msg.method && w.sessionId === msg.sessionId) { waiters.splice(waiters.indexOf(w), 1); w.res(msg.params); }
  }
};
const send = (method, params = {}, sessionId) => new Promise((res, rej) => {
  const id = nextId++;
  pending.set(id, { res, rej });
  sock.send(JSON.stringify({ id, method, params, sessionId }));
});
const once = (method, sessionId, ms = 20000) => new Promise((res, rej) => {
  const w = { method, sessionId, res };
  waiters.push(w);
  setTimeout(() => { const k = waiters.indexOf(w); if (k >= 0) { waiters.splice(k, 1); rej(new Error(`timeout waiting for ${method}`)); } }, ms);
});

/* ---------- run ---------- */
for (let k = 0; k < 50; k++) { try { await fetch(`http://127.0.0.1:${PORT}${BASE}`); break; } catch { await sleep(100); } }

const { targetId } = await send('Target.createTarget', { url: 'about:blank' });
const { sessionId } = await send('Target.attachToTarget', { targetId, flatten: true });
await send('Page.enable', {}, sessionId);
await send('Runtime.enable', {}, sessionId);

let failures = 0;
const gha = !!process.env.GITHUB_ACTIONS;
for (const theme of THEMES) {
  await send('Emulation.setEmulatedMedia', { features: [{ name: 'prefers-color-scheme', value: theme }] }, sessionId);
  for (const path of pages) {
    // One retry on a load timeout: a slow first navigation is an infrastructure hiccup, not a result.
    for (let attempt = 1; ; attempt++) {
      const loaded = once('Page.loadEventFired', sessionId);
      loaded.catch(() => {}); // handled below; never an unhandled rejection
      await send('Page.navigate', { url: `http://127.0.0.1:${PORT}${path}` }, sessionId);
      try { await loaded; break; } catch (e) {
        if (attempt >= 2) { console.log(`a11y: infrastructure failure, not a verdict: ${path}: ${e.message}`); shutdown(); process.exit(2); }
      }
    }
    // Pin the theme explicitly too, as the theme toggle would.
    await send('Runtime.evaluate', { expression: `document.documentElement.setAttribute('data-theme', ${JSON.stringify(theme)})` }, sessionId);
    await send('Runtime.evaluate', { expression: axeSource }, sessionId);
    const expr = `axe.run(document, { runOnly: { type: 'tag', values: ${JSON.stringify(TAGS)} }, resultTypes: ['violations'] })
      .then((r) => JSON.stringify(r.violations.map((v) => {
        const n0 = v.nodes[0] || {};
        const el = n0.target && n0.target.length === 1 ? document.querySelector(n0.target[0]) : null;
        const b = el ? el.getBoundingClientRect() : null;
        return { id: v.id, impact: v.impact, help: v.help, n: v.nodes.length, target: (n0.target || []).join(' '),
          why: (n0.failureSummary || '').split(String.fromCharCode(10)).join(' ').slice(0, 300),
          box: b ? Math.round(b.left) + ',' + Math.round(b.top) + ' ' + Math.round(b.width) + 'x' + Math.round(b.height) + ' scrollY=' + Math.round(scrollY) : '' };
      })))`;
    // Two views are gated: the page as loaded (labs still static), and, on pages with labs, the page
    // after every lab has been scrolled into view, which is what makes the runtime mount it.
    const views = [['', null]];
    const hasLabs = await send('Runtime.evaluate', { expression: `document.querySelectorAll('[data-lab]').length`, returnByValue: true }, sessionId);
    if (hasLabs.result && hasLabs.result.value > 0) views.push([' (labs mounted)', `new Promise((done) => {
        document.querySelectorAll('[data-lab]').forEach((f) => f.scrollIntoView({ behavior: 'instant' }));
        const t0 = Date.now();
        // Scrolls are instant: the page sets scroll-behavior: smooth, and an animated scroll would let
        // axe measure targets mid-motion (seen in CI as random "partially obscured" target-size
        // results). Once every lab has mounted, return to the top: the labs stay mounted, and the
        // result no longer depends on what the last scrollIntoView left under the sticky header.
        const finish = () => { window.scrollTo({ top: 0, left: 0, behavior: 'instant' }); requestAnimationFrame(() => requestAnimationFrame(() => done(document.querySelectorAll('[data-lab] .lab-static').length))); };
        const tick = () => (!document.querySelector('[data-lab] .lab-static') || Date.now() - t0 > 5000)
          ? finish() : setTimeout(tick, 100);
        tick();
      })`]);
    for (const [label, prepare] of views) {
      if (prepare) {
        const p = await send('Runtime.evaluate', { expression: prepare, awaitPromise: true, returnByValue: true }, sessionId);
        if (p.result && p.result.value > 0) console.log(`warn     ${path} [${theme}]  ${p.result.value} lab(s) still static after 5 s`);
      }
      const r = await send('Runtime.evaluate', { expression: expr, awaitPromise: true, returnByValue: true }, sessionId);
      if (r.exceptionDetails) { failures++; console.log(`error    ${path} [${theme}]${label}  axe did not run: ${r.exceptionDetails.text}`); continue; }
      const violations = JSON.parse(r.result.value);
      for (const v of violations) {
        failures++;
        const line = `${path} [${theme}]${label}  ${v.id} (${v.impact}, ${v.n} node${v.n === 1 ? '' : 's'}): ${v.help}; first: ${v.target}${v.box ? ` [box ${v.box}]` : ''}${v.why ? ` | ${v.why}` : ''}`;
        console.log(`error    ${line}`);
        if (gha && failures <= 50) console.log(`::error title=axe ${v.id}::${line}`);
      }
    }
  }
}
await send('Target.closeTarget', { targetId });
sock.close();
shutdown();
console.log(`a11y: ${pages.length} pages x ${THEMES.length} themes, ${failures} violations`);
process.exit(failures ? 1 : 0);
