#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Name-denylist scan (AUTHORING §12.4). The list never lives in the repository, in any form.
// In CI, weekly.yml passes it from the secret NAME_DENYLIST of the environment "name-denylist"
// (deployment branches: main only; never a repository secret) through the NAME_DENYLIST
// environment variable (one name per line), on main and on schedule only. Locally, point --file at an
// untracked list (the pre-commit hook uses .git/info/name-denylist).
//
//   NAME_DENYLIST="$(cat list)" node scripts/ci/name-denylist-scan.mjs [--history]
//   node scripts/ci/name-denylist-scan.mjs --file .git/info/name-denylist
//
// Output names the file and line, never the matched name, so the CI log does not leak the list.
// --history also scans every commit message, author and committer in the checked-out history.

import { readFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { ROOT, listFiles, readText, Findings, args } from './lib.mjs';

const a = args();
const f = new Findings('name-denylist-scan');
let raw = process.env.NAME_DENYLIST || '';
if (a.opt('file')) raw = readFileSync(a.opt('file'), 'utf8');
const names = raw.split(/\r?\n/).map((s) => s.trim()).filter((s) => s && !s.startsWith('#'));
if (!names.length) {
  console.log('name-denylist-scan: no list given (NAME_DENYLIST is empty); nothing to scan');
  // An empty secret on main is a configuration problem, not a pass.
  process.exit(a.flag('require') ? 2 : 0);
}
const needles = names.map((n) => n.toLowerCase());

const hit = (text) => {
  const lower = text.toLowerCase();
  return needles.some((n) => lower.includes(n));
};

let files = 0;
for (const p of listFiles()) {
  const text = readText(p);
  if (text === null) continue;
  files++;
  text.split('\n').forEach((line, k) => { if (hit(line)) f.error(p, k + 1, 'contains a denylisted name'); });
}

if (a.flag('history')) {
  const log = execFileSync('git', ['log', '--format=%H%x00%an %ae%x00%cn %ce%x00%B%x1e'], { cwd: ROOT, encoding: 'utf8', maxBuffer: 1 << 28 });
  for (const rec of log.split('\x1e').map((r) => r.trim()).filter(Boolean)) {
    const [sha, ...rest] = rec.split('\0');
    if (hit(rest.join('\n'))) f.error(`commit ${sha.slice(0, 12)}`, 0, 'author, committer or message contains a denylisted name');
  }
}
console.log(`name-denylist-scan: ${names.length} names, ${files} text files${a.flag('history') ? ', full history' : ''}`);
process.exit(f.finish());
