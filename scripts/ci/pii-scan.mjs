#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Generic PII scan (AUTHORING §12.1, §12.2). Public patterns only:
//   - home-directory paths: /home/<x>/, /Users/<x>/, C:\Users\<x>\
//   - agent scratch paths that leak a local machine layout: /tmp/claude-<n>/
//   - any email address other than feedback@indicogni.com
// The name denylist (§12.4) is a separate scan, name-denylist-scan.mjs, run only on main.
//
//   node scripts/ci/pii-scan.mjs                     every tracked (and new, unignored) text file
//   node scripts/ci/pii-scan.mjs --commits A..B      also commit messages and author/committer emails in A..B
//
// Commit trailers may carry a noreply address (GitHub's or a co-author's); files may not.

import { execFileSync } from 'node:child_process';
import { ROOT, listFiles, readText, Findings, args } from './lib.mjs';

const ALLOWED_EMAIL = 'feedback@indicogni.com';
// Assembled from parts so that this file does not match its own patterns.
const SEP = '[A-Za-z0-9._-]+';
const PATTERNS = [
  [new RegExp(`/${'home'}/${SEP}/`), 'home-directory path'],
  [new RegExp(`/${'Users'}/${SEP}/`), 'home-directory path'],
  [new RegExp(`[Cc]:\\\\${'Users'}\\\\${SEP}\\\\`), 'home-directory path'],
  [new RegExp(`/tmp/${'claude'}-\\d+/`), 'local scratch path'],
];
const EMAIL = /[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}/g;
// Files whose text is third-party legal boilerplate.
const SKIP = new Set(['LICENSE', 'LICENSE-TEXT']);

function scanText(text, onHit, { allowNoreply = false } = {}) {
  text.split('\n').forEach((line, k) => {
    for (const [rx, what] of PATTERNS) if (rx.test(line)) onHit(k + 1, `${what}: ${redact(line.match(rx)[0])}`);
    for (const m of line.matchAll(EMAIL)) {
      const addr = m[0].toLowerCase();
      if (addr === ALLOWED_EMAIL) continue;
      if (allowNoreply && /(^|[.+])noreply@|^\d+\+[^@]+@users\.noreply\.github\.com$/.test(addr)) continue;
      onHit(k + 1, `email address other than ${ALLOWED_EMAIL}: ${redact(m[0])}`);
    }
  });
}

/** Show enough to find the hit, not enough to republish it in a CI log. */
function redact(s) {
  return s.replace(/([/\\])(home|Users)([/\\])([^/\\]+)/, (a, s1, h, s2, u) => `${s1}${h}${s2}${u[0]}***`)
    .replace(/^([^@]{1,2})[^@]*@/, '$1***@');
}

const a = args();
const f = new Findings('pii-scan');
let scanned = 0;
for (const p of listFiles()) {
  if (SKIP.has(p)) continue;
  const text = readText(p);
  if (text === null) continue;
  scanned++;
  scanText(text, (line, msg) => f.error(p, line, msg));
}

const range = a.opt('commits');
if (range) {
  let log = '';
  try {
    log = execFileSync('git', ['log', '--format=%H%x00%an <%ae>%x00%cn <%ce>%x00%B%x1e', range], { cwd: ROOT, encoding: 'utf8', maxBuffer: 1 << 26 });
  } catch (e) {
    f.error('', 0, `cannot read commits ${range}: ${e.message.split('\n')[0]}`);
  }
  for (const rec of log.split('\x1e').map((r) => r.trim()).filter(Boolean)) {
    const [sha, author, committer, body] = rec.split('\0');
    const where = `commit ${sha.slice(0, 12)}`;
    scanText([author, committer, body].join('\n'), (line, msg) => f.error(where, 0, msg), { allowNoreply: true });
  }
}
console.log(`pii-scan: ${scanned} text files${range ? `, commits ${range}` : ''}`);
process.exit(f.finish());
