#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Local preview server for the built site. Zero dependencies.
//
//   node site/serve.mjs [--dir dist] [--port 8787] [--host 127.0.0.1]
//
// It applies dist/_headers (so the real Content-Security-Policy is in force
// while you look at the pages) and dist/_redirects (so short URLs work), and
// serves dist/learn/tla-plus/404.html for anything it cannot find. It listens
// on the loopback interface only, unless you pass --host.

import { createServer } from 'node:http';
import { readFileSync, existsSync, statSync, createReadStream } from 'node:fs';
import { join, resolve, extname, dirname, relative, isAbsolute, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

const REPO = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2);
const arg = (name, dflt) => { const k = args.indexOf(`--${name}`); return k >= 0 ? args[k + 1] : dflt; };
const DIR = resolve(arg('dir', join(REPO, 'dist')));
const PORT = Number(arg('port', 8787));
const HOST = arg('host', '127.0.0.1');

const TYPES = {
  '.html': 'text/html; charset=utf-8', '.css': 'text/css; charset=utf-8', '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8', '.json': 'application/json; charset=utf-8', '.svg': 'image/svg+xml',
  '.xml': 'application/xml; charset=utf-8', '.txt': 'text/plain; charset=utf-8', '.png': 'image/png', '.ico': 'image/x-icon',
};

/** Parse Cloudflare-style _headers: a path pattern line, then indented "Name: value" lines. */
function loadHeaders() {
  const p = join(DIR, '_headers');
  if (!existsSync(p)) return [];
  const rules = [];
  let cur = null;
  for (const line of readFileSync(p, 'utf8').split('\n')) {
    if (!line.trim() || line.trim().startsWith('#')) continue;
    if (!/^\s/.test(line)) { cur = { pattern: line.trim(), headers: [] }; rules.push(cur); continue; }
    const m = /^\s+([^:]+):\s*(.*)$/.exec(line);
    if (m && cur) cur.headers.push([m[1].trim(), m[2].trim()]);
  }
  return rules;
}

function loadRedirects() {
  const p = join(DIR, '_redirects');
  if (!existsSync(p)) return new Map();
  const map = new Map();
  for (const line of readFileSync(p, 'utf8').split('\n')) {
    const [from, to, code] = line.trim().split(/\s+/);
    if (from && to) map.set(from, { to, code: Number(code) || 301 });
  }
  return map;
}

const matches = (pattern, path) => {
  if (pattern.endsWith('*')) return path.startsWith(pattern.slice(0, -1));
  return pattern === path;
};

const server = createServer((req, res) => {
  // Reload on every request, so a rebuild needs no restart.
  const headerRules = loadHeaders();
  const redirects = loadRedirects();
  let path;
  try { path = decodeURIComponent(new URL(req.url, 'http://x').pathname); } catch { res.writeHead(400).end('bad request'); return; }
  for (const r of headerRules) if (matches(r.pattern, path)) for (const [k, v] of r.headers) res.setHeader(k, v);
  // Never cache while previewing.
  res.setHeader('Cache-Control', 'no-store');
  const red = redirects.get(path);
  if (red) { res.writeHead(red.code, { Location: red.to }).end(); return; }
  if (req.method !== 'GET' && req.method !== 'HEAD') { res.writeHead(405).end(); return; }
  let file = resolve(DIR, '.' + path);
  // A plain prefix test would let /..%2Fdist-old/x through to a sibling folder named like DIR.
  const inside = relative(DIR, file);
  if (inside === '..' || inside.startsWith('..' + sep) || isAbsolute(inside)) { res.writeHead(403).end(); return; }
  if (existsSync(file) && statSync(file).isDirectory()) {
    if (!path.endsWith('/')) { res.writeHead(301, { Location: path + '/' }).end(); return; }
    file = join(file, 'index.html');
  }
  let status = 200;
  if (!existsSync(file) || !statSync(file).isFile()) {
    status = 404;
    file = join(DIR, 'learn', 'tla-plus', '404.html');
    if (!existsSync(file)) { res.writeHead(404, { 'Content-Type': 'text/plain' }).end('not found'); return; }
  }
  res.writeHead(status, { 'Content-Type': TYPES[extname(file)] || 'application/octet-stream' });
  if (req.method === 'HEAD') { res.end(); return; }
  createReadStream(file).pipe(res);
});

server.listen(PORT, HOST, () => {
  console.log(`serving ${DIR} at http://${HOST}:${PORT}/learn/tla-plus/ (headers from _headers, short URLs from _redirects)`);
});
