#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Built-HTML scan (AUTHORING §9.7, §10 site.yml), run on the output of site/build.mjs. It repeats
// the build's own CSP lint with an independent implementation, so a regression in one is caught by
// the other.
//
//   node scripts/ci/html-scan.mjs [--dist dist]
//
// HTML: no external URL in any src, srcset, poster, data or <link href>; no inline <script> body,
// no <style> element, no style= attribute, no on*= handler, no javascript: URL; every root-absolute
// src/href starts with /learn/tla-plus/. Anchors may link out; <link rel=canonical> may name the
// course's public URL.
// JS and CSS: no eval(, new Function(, Function(, setAttribute('style', document.write, string
// timers; no external URL in CSS url() or @import.

import { readFileSync, readdirSync, statSync, existsSync } from 'node:fs';
import { join, relative, resolve } from 'node:path';
import { ROOT, Findings, args } from './lib.mjs';

const a = args();
const DIST = resolve(ROOT, a.opt('dist', 'dist'));
const BASE = '/learn/tla-plus/';
const f = new Findings('html-scan');
if (!existsSync(DIST)) { console.error(`html-scan: ${DIST} does not exist; run node site/build.mjs first`); process.exit(2); }

const walk = (d) => readdirSync(d).flatMap((n) => { const p = join(d, n); return statSync(p).isDirectory() ? walk(p) : [p]; });
const files = walk(DIST);
const ext = (u) => /^(https?:)?\/\//i.test(u.trim());
const lineOf = (s, i) => s.slice(0, i).split('\n').length;

let html = 0, js = 0, css = 0;
for (const file of files) {
  const rel = `dist/${relative(DIST, file).replace(/\\/g, '/')}`;
  const s = readFileSync(file, 'utf8');
  if (file.endsWith('.html')) {
    html++;
    // Drop <pre>/<code> text? No: built pages escape code, so a literal "<script" can only be markup.
    for (const m of s.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script\s*>/gi)) {
      const attrs = m[1];
      if (!/\bsrc\s*=/.test(attrs) && m[2].trim()) {
        // JSON data islands are data, not script, and CSP does not run them.
        if (!/type\s*=\s*"application\/(ld\+)?json"/i.test(attrs)) f.error(rel, lineOf(s, m.index), 'inline <script> body (CSP script-src \'self\')');
      }
    }
    for (const m of s.matchAll(/<style\b/gi)) f.error(rel, lineOf(s, m.index), '<style> element (CSP style-src \'self\')');
    for (const m of s.matchAll(/<[a-z][^>]*?\sstyle\s*=\s*["']/gi)) f.error(rel, lineOf(s, m.index), 'inline style= attribute (CSP style-src \'self\')');
    for (const m of s.matchAll(/<[a-z][^>]*?\son[a-z]+\s*=\s*["']/gi)) f.error(rel, lineOf(s, m.index), 'inline event handler (on*=)');
    for (const m of s.matchAll(/\b(href|src)\s*=\s*["']\s*javascript:/gi)) f.error(rel, lineOf(s, m.index), 'javascript: URL');
    for (const m of s.matchAll(/<([a-z]+)\b[^>]*?\s(src|srcset|poster|data|href|action|formaction)\s*=\s*(["'])(.*?)\3/gi)) {
      const [, tag, attr, , val] = m;
      const ln = lineOf(s, m.index);
      const t = tag.toLowerCase(), at = attr.toLowerCase();
      // <link rel=canonical|alternate> names this page's public URL; it loads nothing.
      const linkRel = t === 'link' ? (/\srel\s*=\s*["']([^"']*)["']/i.exec(m[0])?.[1] || '').toLowerCase() : '';
      if (t === 'link' && /^(canonical|alternate)$/.test(linkRel)) {
        if (ext(val) && !val.startsWith(`https://indicogni.com${BASE}`)) f.error(rel, ln, `<link rel=${linkRel}> points outside the course URL: ${val}`);
      } else if (at === 'href' && t === 'a') {
        if (ext(val) && /target\s*=\s*["']_blank/i.test(m[0]) && !/rel\s*=\s*["'][^"']*noopener/i.test(m[0])) f.warn(rel, ln, `target=_blank link without rel="noopener": ${val}`);
      } else if (ext(val) || (at === 'srcset' && val.split(',').some((x) => ext(x.trim().split(/\s+/)[0])))) {
        f.error(rel, ln, `external URL in <${t} ${at}>: ${val}`);
      }
      const paths = at === 'srcset' ? val.split(',').map((x) => x.trim().split(/\s+/)[0]) : [val];
      for (const pth of paths) if (/^\/(?!\/)/.test(pth) && !pth.startsWith(BASE)) f.error(rel, ln, `root-absolute path outside ${BASE}: ${pth}`);
    }
  } else if (/\.(m?js)$/.test(file)) {
    js++;
    const rules = [
      [/(^|[^.\w$])eval\s*\(/, 'eval('],
      [/\bnew\s+Function\s*\(/, 'new Function('],
      [/(^|[^.\w$])Function\s*\(/, 'Function('],
      [/setAttribute\s*\(\s*["']style["']/, "setAttribute('style', …)"],
      [/\bdocument\.write(ln)?\s*\(/, 'document.write('],
      [/\bset(Timeout|Interval)\s*\(\s*["'`]/, 'string timer (setTimeout with code)'],
      [/\.innerHTML\s*=\s*[^;]*\b(location|document\.cookie)\b/, 'innerHTML from location/cookie'],
      [/\bimport\s*\(\s*["'`]https?:/, 'dynamic import of an external URL'],
      [/\bfetch\s*\(\s*["'`]https?:/, 'fetch of an external URL'],
      [/\bnew\s+WebSocket\s*\(/, 'WebSocket'],
      [/\bnavigator\.sendBeacon\b/, 'sendBeacon'],
      [/\blocalStorage\.clear\s*\(/, 'localStorage.clear() (the origin is shared with other courses, §9.7)'],
    ];
    s.split('\n').forEach((line, k) => {
      const code = line.replace(/\/\/.*$/, '');
      for (const [rx, what] of rules) if (rx.test(code)) f.error(rel, k + 1, `${what} in shipped JavaScript`);
    });
  } else if (file.endsWith('.css')) {
    css++;
    for (const m of s.matchAll(/(?:url\(\s*["']?|@import\s+["'])(https?:)?\/\//gi)) f.error(rel, lineOf(s, m.index), 'external URL in CSS');
  }
}
console.log(`html-scan: ${html} HTML, ${js} JS, ${css} CSS files in ${relative(ROOT, DIST) || DIST}`);
process.exit(f.finish());
