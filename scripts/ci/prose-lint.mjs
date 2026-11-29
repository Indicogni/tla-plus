#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Prose lint for every learner-facing Markdown file (AUTHORING §2, §11.2, §11.6, §11.7).
//
//   node scripts/ci/prose-lint.mjs                 whole tree; every lesson, AI item and gate needs an AUDIT-LOG entry
//   node scripts/ci/prose-lint.mjs --base <ref>    pull-request mode: AUDIT-LOG rules apply to lessons changed since <ref>
//
// The word, framing and number rules are the site build's own (site/lib/lint.mjs lintProse), so a
// lesson and a README are judged the same way. The site build lints lessons and two pages; this
// script covers the rest: READMEs, CONCEPTS, HINTS, EXPLAIN and answer files, checkpoint, capstone
// and drill prose, solutions, START, CONTRIBUTING.
//
// Not linted: untrusted fixtures (AI output and a teammate's PR are meant to overclaim), generated
// files, builder documents (AUTHORING, DECISIONS, AUDIT-LOG, BUILDER-NOTES, AGENTS), and the
// engine/site test fixtures.
//
// AUDIT-LOG (§11.7): one `### <ID> · <title> · <date> · <role>` entry per lesson, AI item and gate.
// A `lint-allow: proves` marker must be justified in AUDIT-LOG (§11.6): an entry line names its ID
// and the word "proves".

import { readFileSync, existsSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT, listFiles, readText, Findings, args, changedFiles, isGenerated, isUntrusted } from './lib.mjs';

const md = await import(join(ROOT, 'site/lib/md.mjs'));
const lint = await import(join(ROOT, 'site/lib/lint.mjs'));

const BUILDER_DOCS = new Set(['AUTHORING.md', 'DECISIONS.md', 'AUDIT-LOG.md', 'BUILDER-NOTES.md', 'AGENTS.md']);
const SCOPE = /^(chapters|checkpoints|capstones|drills|solutions|site\/pages|my-system-template|docs)\/|^(README|START|CONTRIBUTING|SECURITY|NOTICE)\.md$/;
const SKIP = /^(scripts\/selftest|site\/test-fixtures)\//;

const a = args();
const base = a.opt('base');
const f = new Findings('prose-lint');

/** Teammate files in review/ are fixtures; REVIEW.md is the course's task text. */
function lintable(p) {
  if (!p.endsWith('.md') || BUILDER_DOCS.has(p) || SKIP.test(p) || isGenerated(p) || !SCOPE.test(p)) return false;
  if (/(^|\/)NOTES\.md$/.test(p)) return false; // learner-owned once generated
  if (/(^|\/)PR\.md$/.test(p)) return false; // a teammate's PR description (§7.9) is meant to be confident
  if (/UNTRUSTED FIXTURE/.test((readText(p) || '').split('\n')[0])) return false;
  if (isUntrusted(p)) {
    if (/\/ai\/[^/]+\/output\//.test(p)) return false;
    if (/\/review\//.test(p)) return p.endsWith('/REVIEW.md');
    if (/^capstones\/[^/]+\/impl\//.test(p)) return /\/README\.md$/.test(p) && !/UNTRUSTED/.test(readText(p).split('\n')[0]);
  }
  return true;
}

// Lesson prose is the site build's job too; both run the same lintProse, and duplicates are harmless.
const files = listFiles();
let n = 0;
for (const p of files.filter(lintable)) {
  const text = readText(p);
  if (text === null) continue;
  n++;
  const fm = md.parseFrontMatter(text);
  const body = fm.data ? fm.body : text;
  const line0 = fm.data ? fm.bodyLine : 1;
  // A Report-compatible adapter: lintProse calls report.error(file, line, msg).
  lint.lintProse(p, body, line0, { error: (file, line, msg) => f.error(file, line, msg), warn: (file, line, msg) => f.warn(file, line, msg) });
}

/* ---------------- AUDIT-LOG ---------------- */

const audit = existsSync(join(ROOT, 'AUDIT-LOG.md')) ? readFileSync(join(ROOT, 'AUDIT-LOG.md'), 'utf8') : '';
const entryIds = new Set();
for (const m of audit.matchAll(/^###\s+`?([0-9]{2}-(?:[0-9]{2}|ai\d+|gate(?:-twin)?|review|mx))`?\s*·/gm)) entryIds.add(m[1]);
// Entries may also list several IDs in one heading ("### 05-01, 05-02 · ...").
for (const m of audit.matchAll(/^###\s+([^·\n]+)·/gm)) {
  for (const id of m[1].match(/\b\d\d-(?:\d\d|ai\d+|gate(?:-twin)?|review|mx)\b/g) || []) entryIds.add(id);
  // Ranges: "08-01 to 08-05", "15-ai1 to 15-ai12".
  for (const r of m[1].matchAll(/\b(\d\d)-(ai)?(\d+)\s+(?:to|-|–)\s+\1-\2(\d+)\b/g)) {
    for (let k = Number(r[3]); k <= Number(r[4]); k++) entryIds.add(`${r[1]}-${r[2] || ''}${r[2] ? k : String(k).padStart(2, '0')}`);
  }
}

const needs = new Map(); // id -> file that requires it
for (const p of files) {
  let m;
  if ((m = /^chapters\/(\d\d)-[^/]+\/lessons\/(\d\d)-[a-z0-9-]+\.md$/.exec(p))) needs.set(`${m[1]}-${m[2]}`, p);
  else if ((m = /^chapters\/(\d\d)-[^/]+\/ai\/(\d+)-[^/]+\/README\.md$/.exec(p))) needs.set(`${m[1]}-ai${m[2]}`, p);
  else if ((m = /^chapters\/(\d\d)-[^/]+\/gate\/README\.md$/.exec(p))) needs.set(`${m[1]}-gate`, p);
  else if ((m = /^chapters\/(\d\d)-[^/]+\/gate\/twin\/README\.md$/.exec(p))) needs.set(`${m[1]}-gate-twin`, p);
}

const changed = changedFiles(base);
if (base && changed === null) f.error('', 0, `cannot diff against ${base}; fetch the base ref (actions/checkout fetch-depth: 0)`);
const changedSet = new Set(changed || []);
const auditTouched = changedSet.has('AUDIT-LOG.md');
for (const [id, p] of needs) {
  // A lesson's entry covers its own file; in PR mode only changed items are judged.
  const relevant = !base || changedSet.has(p) || [...changedSet].some((c) => c.startsWith(p.replace(/README\.md$/, '')) && /\/(ai|gate)\//.test(p));
  if (!relevant) continue;
  if (!entryIds.has(id)) f.error(p, 1, `no AUDIT-LOG.md entry for ${id} (AUTHORING §11.7: "### ${id} · <title> · <date> · <role>")`);
  else if (base && !auditTouched) f.warn(p, 1, `${id} changed but AUDIT-LOG.md did not; add a dated entry for this change`);
}

// lint-allow: proves needs a justification in AUDIT-LOG.
for (const p of files.filter(lintable)) {
  const text = readText(p);
  if (!text || !/lint-allow:\s*proves/.test(text)) continue;
  const id = /^chapters\/(\d\d)-[^/]+\/lessons\/(\d\d)-/.exec(p);
  const key = id ? `${id[1]}-${id[2]}` : p;
  const justified = audit.split('\n').some((l) => l.includes(key) && /prove/i.test(l)) ||
    audit.split(/^### /m).some((sec) => sec.startsWith(key) && /lint-allow: proves|prove/i.test(sec));
  if (!justified) f.error(p, 1, `lint-allow: proves is used here but AUDIT-LOG.md has no justification naming ${key} (§11.6)`);
}

console.log(`prose-lint: ${n} files${base ? `, AUDIT-LOG rules for changes since ${base}` : ''}`);
process.exit(f.finish());
