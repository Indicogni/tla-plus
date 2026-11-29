#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Security headers asserted on a local static serve (AUTHORING §9.7, §10 site.yml).
// Starts site/serve.mjs (which applies dist/_headers and dist/_redirects) on a loopback port,
// requests a page, an asset, a short URL and a missing path, and requires every response to carry
// exactly the §9.7 header values. The expected values are written here from the spec, not read
// from dist/_headers, so a weakened _headers file fails.
//
//   node scripts/ci/headers-check.mjs [--dist dist] [--port 8791]

import { spawn } from 'node:child_process';
import { existsSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { ROOT, Findings, args } from './lib.mjs';

const EXPECTED = {
  'strict-transport-security': 'max-age=31536000',
  'content-security-policy': "default-src 'self'; script-src 'self'; style-src 'self'; img-src 'self'; font-src 'self'; connect-src 'self'; worker-src 'self'; object-src 'none'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'",
  'x-content-type-options': 'nosniff',
  'x-frame-options': 'DENY',
  'referrer-policy': 'strict-origin-when-cross-origin',
  'permissions-policy': 'camera=(), microphone=(), geolocation=(), browsing-topics=()',
};
const FORBIDDEN = ['set-cookie', 'access-control-allow-origin'];

const a = args();
const dist = resolve(ROOT, a.opt('dist', 'dist'));
const port = Number(a.opt('port', '8791'));
const f = new Findings('headers-check');
if (!existsSync(join(dist, '_headers'))) { console.error(`headers-check: ${dist}/_headers missing; run node site/build.mjs first`); process.exit(2); }

const server = spawn(process.execPath, [join(ROOT, 'site/serve.mjs'), '--dir', dist, '--port', String(port), '--host', '127.0.0.1'], { stdio: ['ignore', 'pipe', 'pipe'] });
let serverLog = '';
server.stdout.on('data', (d) => { serverLog += d; });
server.stderr.on('data', (d) => { serverLog += d; });

const base = `http://127.0.0.1:${port}`;
async function waitUp() {
  for (let k = 0; k < 50; k++) {
    try { await fetch(`${base}/learn/tla-plus/`, { redirect: 'manual' }); return; } catch { await new Promise((r) => setTimeout(r, 100)); }
  }
  throw new Error(`site/serve.mjs did not start: ${serverLog.trim()}`);
}

const CHECKS = [
  ['/learn/tla-plus/', 200],
  ['/learn/tla-plus/assets/course.css', 200],
  ['/learn/tla-plus/03-01', [301, 302, 307, 308]],
  ['/learn/tla-plus/no-such-page/', 404],
];

try {
  await waitUp();
  for (const [path, want] of CHECKS) {
    const r = await fetch(base + path, { redirect: 'manual' });
    const okStatus = Array.isArray(want) ? want.includes(r.status) : r.status === want;
    if (!okStatus) f.error(path, 0, `status ${r.status}, expected ${want}`);
    for (const [h, v] of Object.entries(EXPECTED)) {
      const got = r.headers.get(h);
      if (got === null) f.error(path, 0, `missing header ${h}`);
      else if (got.trim() !== v) f.error(path, 0, `${h} is "${got}", expected "${v}"`);
    }
    for (const h of FORBIDDEN) if (r.headers.get(h) !== null) f.error(path, 0, `unexpected header ${h}`);
    console.log(`${okStatus ? 'ok  ' : 'FAIL'}  ${r.status}  ${path}`);
  }
} catch (e) {
  f.error('', 0, e.message);
} finally {
  server.kill();
}
process.exit(f.finish());
