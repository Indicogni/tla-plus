#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// The shared settings every workflow must have (AUTHORING §10), checked line by line so that
// they hold even where actionlint and zizmor have no opinion:
//   - top-level `permissions:` granting `contents: read` and nothing broader, anywhere;
//   - every remote `uses:` pinned to a full 40-hex commit SHA with the tag in a `# vX` comment;
//   - every actions/checkout step sets `persist-credentials: false`;
//   - no `pull_request_target` and no `workflow_run` trigger;
//   - no `secrets.` in a workflow that a pull request triggers;
//   - no `${{ github.event.* }}` / `github.head_ref` expanded inside a `run:` script;
//   - no `curl | sh` style pipes; every job has `timeout-minutes`; runners are pinned
//     (ubuntu-24.04, not -latest).
// deploy.yml (backlog, §10) is the only workflow that may hold write scope; it does not exist yet.
//
//   node scripts/ci/workflow-lint.mjs

import { readdirSync, existsSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT, readText, Findings } from './lib.mjs';

const f = new Findings('workflow-lint');
const dir = join(ROOT, '.github/workflows');
const files = existsSync(dir) ? readdirSync(dir).filter((n) => /\.ya?ml$/.test(n)).sort() : [];
if (!files.length) f.error('.github/workflows', 0, 'no workflows');

for (const n of files) {
  const p = `.github/workflows/${n}`;
  const text = readText(p);
  const lines = text.split('\n');
  const isDeploy = n === 'deploy.yml';

  // Top-level keys.
  const top = (key) => lines.findIndex((l) => new RegExp(`^${key}:`).test(l));
  const permAt = top('permissions');
  if (permAt < 0) f.error(p, 1, 'no top-level permissions: block');
  else {
    const block = [];
    for (let k = permAt + 1; k < lines.length && /^\s+\S/.test(lines[k]); k++) block.push(lines[k].trim());
    if (!block.includes('contents: read') || block.some((b) => !/^(#|contents: read$)/.test(b))) f.error(p, permAt + 1, 'top-level permissions must be exactly `contents: read`');
  }
  lines.forEach((l, k) => {
    if (/:\s*write\b/.test(l.replace(/#.*$/, '')) && /^\s+[a-z-]+:\s*write/.test(l) && !isDeploy) f.error(p, k + 1, `write permission outside deploy.yml: ${l.trim()}`);
    if (/^\s*permissions:\s*write-all|read-all/.test(l)) f.error(p, k + 1, 'blanket permissions');
  });

  // Triggers.
  const onAt = top('on');
  const onBlock = [];
  for (let k = onAt + 1; onAt >= 0 && k < lines.length && (/^\s/.test(lines[k]) || !lines[k].trim()); k++) onBlock.push(lines[k]);
  const triggers = onBlock.filter((l) => /^ {2}[a-z_]+:?/.test(l)).map((l) => l.trim().replace(/:.*$/, ''));
  if (/pull_request_target/.test(text)) f.error(p, 0, 'pull_request_target is forbidden');
  if (triggers.includes('workflow_run')) f.error(p, 0, 'workflow_run is forbidden (it runs with secrets after untrusted runs)');
  if (triggers.includes('pull_request')) lines.forEach((l, k) => { if (/\bsecrets\./.test(l)) f.error(p, k + 1, 'secrets in a workflow that pull requests trigger'); });

  // uses: pins.
  lines.forEach((l, k) => {
    const m = /^\s*(?:-\s*)?uses:\s*([^\s#]+)\s*(#\s*(\S+))?/.exec(l);
    if (!m) return;
    const ref = m[1];
    if (ref.startsWith('./')) return;
    if (ref.startsWith('docker://')) { if (!/@sha256:[0-9a-f]{64}$/.test(ref)) f.error(p, k + 1, `docker action not pinned by digest: ${ref}`); return; }
    if (!/^[\w.-]+\/[\w./-]+@[0-9a-f]{40}$/.test(ref)) f.error(p, k + 1, `uses: not pinned to a full commit SHA: ${ref}`);
    else if (!m[3]) f.error(p, k + 1, `uses: ${ref} has no "# <tag>" comment`);
  });

  // checkout steps: persist-credentials false within the step.
  lines.forEach((l, k) => {
    if (!/uses:\s*actions\/checkout@/.test(l)) return;
    const indent = l.search(/\S/);
    let ok = false;
    for (let j = k + 1; j < lines.length; j++) {
      const s = lines[j];
      if (s.trim() && s.search(/\S/) <= indent - 2 && /^\s*-\s/.test(s)) break;
      if (s.trim() && s.search(/\S/) < indent - 2) break;
      if (/persist-credentials:\s*false/.test(s)) { ok = true; break; }
    }
    if (!ok) f.error(p, k + 1, 'actions/checkout without persist-credentials: false');
  });

  // run: scripts must not expand untrusted contexts.
  let inRun = false, runIndent = 0;
  lines.forEach((l, k) => {
    const ind = l.search(/\S/);
    const rm = /^(\s*)(?:-\s*)?run:\s*(.*)$/.exec(l);
    if (rm) { inRun = true; runIndent = rm[1].length; checkRun(rm[2], k); return; }
    if (inRun && l.trim() && ind <= runIndent) inRun = false;
    if (inRun) checkRun(l, k);
  });
  function checkRun(s, k) {
    if (/\$\{\{\s*(github\.event\.|github\.head_ref|inputs\.)/.test(s)) f.error(p, k + 1, `untrusted context expanded inside run: (pass it through env:): ${s.trim()}`);
    if (/\b(curl|wget)\b[^|#]*\|\s*(sudo\s+)?(ba|z)?sh\b/.test(s)) f.error(p, k + 1, `pipe from the network into a shell: ${s.trim()}`);
  }

  // Jobs: timeout-minutes and pinned runners.
  const jobsAt = top('jobs');
  if (jobsAt >= 0) {
    const jobStarts = [];
    for (let k = jobsAt + 1; k < lines.length; k++) if (/^ {2}[A-Za-z0-9_-]+:\s*$/.test(lines[k])) jobStarts.push(k);
    jobStarts.forEach((s, i) => {
      const end = jobStarts[i + 1] ?? lines.length;
      const body = lines.slice(s, end).join('\n');
      if (!/^\s{4}timeout-minutes:/m.test(body)) f.error(p, s + 1, `job ${lines[s].trim()} has no timeout-minutes`);
      const ro = /^\s{4}runs-on:\s*(\S+)/m.exec(body);
      if (ro && /-latest$/.test(ro[1])) f.error(p, s + 1, `job ${lines[s].trim()} runs on ${ro[1]}; pin the runner image`);
    });
  }
}
console.log(`workflow-lint: ${files.length} workflows`);
process.exit(f.finish());
