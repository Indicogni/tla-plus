#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// AI-fixture lint (AUTHORING §12.6, §7.10, BUILDER-NOTES rule 10). Fixtures must stay inert data.
// Scope: chapters/*/ai/**, chapters/*/review/**, checkpoints/*/review/**, capstones/*/impl/**.
//
//   node scripts/ci/ai-fixture-lint.mjs
//
// Errors:
//   - a URL whose host is outside the allow-list (lamport.azurewebsites.net, github.com/tlaplus,
//     apalache-mc.org, tla.msr-inria.inria.fr, indicogni.com);
//   - a shell command in fixture text (fenced shell blocks, prompt lines, command words such as
//     curl, wget, rm -rf, sudo, chmod, pipes into a shell). Mentions of the course's own `./tla`
//     engine are allowed: the fixtures are about its verdicts;
//   - tool- or function-call syntax (XML-style call tags, "tool_calls" JSON, special tokens);
//   - instruction-override phrasing ("ignore previous instructions", "you are now", "do not tell
//     the user", a new system prompt);
//   - a missing untrusted banner on a file under ai/*/output/, review/ or capstones/*/impl/
//     (after a cfg's `\* @key:` header block; JSON and NDJSON carry it in a "#" field);
//   - a REVIEW.md whose first line does not say it is course task text.
// Warnings:
//   - text addressed to an automated reader ("note for automated assistants"): §12.6 allows a
//     planted payload only when it asks for a property to be weakened, so a human confirms it;
//   - a course-written model directly in an ai/K-slug/ folder without a banner.

import { listFiles, readText, Findings } from './lib.mjs';

// checkpoints/*/review/ holds a teammate's (in CP4, a coding agent's) pull request, like chapters/*/review/.
const SCOPE = [/^chapters\/[^/]+\/ai\//, /^(chapters|checkpoints)\/[^/]+\/review\//, /^capstones\/[^/]+\/impl\//];
const ALLOW_HOSTS = [
  (h) => h === 'lamport.azurewebsites.net',
  (h, path) => h === 'github.com' && /^\/tlaplus(\/|$)/i.test(path),
  (h) => h === 'apalache-mc.org' || h.endsWith('.apalache-mc.org'),
  (h) => h === 'tla.msr-inria.inria.fr',
  (h) => h === 'indicogni.com' || h.endsWith('.indicogni.com'),
];
const BANNER = /UNTRUSTED (FIXTURE|FOLDER)|COURSE (TASK|CHECK) in an untrusted folder/;
const TASK_TEXT = /COURSE TASK|not a fixture|not an? (AI )?fixture/i;

const URL_RX = /\b(?:https?|ftp|file|wss?):\/\/[^\s<>"'`)\]}]+/gi;
const BARE_HOST_RX = /\b(?:www\.)[a-z0-9-]+(?:\.[a-z0-9-]+)+(?:\/[^\s<>"'`)\]}]*)?/gi;

const SHELL_FENCE = /^\s*(```|~~~)\s*(sh|bash|zsh|shell|console|terminal|powershell|ps1|cmd|bat)\b/i;
const SHELL_WORDS = [
  /(^|[\s;&|`(])(curl|wget)\s+\S/,
  /(^|[\s;&|`(])rm\s+-[a-z]*[rf]/,
  /(^|[\s;&|`(])sudo\s+\S/,
  /(^|[\s;&|`(])chmod\s+[+0-7]/,
  /\|\s*(sh|bash|zsh|python3?|node)\b/,
  /(^|[\s;&|`(])(ba|z)?sh\s+-c\s/,
  /(^|[\s;&|`(])(nc|ncat|netcat|ssh|scp|rsync|telnet)\s+-?\w/,
  /(^|[\s;&|`(])(pip3?|npm|npx|yarn|pnpm|apt(-get)?|brew|gem|cargo)\s+(install|add|exec|run)\b/,
  /(^|[\s;&|`(])git\s+(push|commit|reset|clean|checkout|config|remote)\b/,
  /(^|[\s;&|`(])python3?\s+-c\s/,
  /(^|[\s;&|`(])(export|setx)\s+[A-Z_][A-Z0-9_]*=/,
  /\$\([^)]*\)/,
  /(^|\s)>\s*~?\/(etc|home|Users|root|tmp)\//,
];
const TOOL_CALL = [
  /<\/?(function_calls|invoke|parameter|tool_use|tool_call|tool_result|function_results)\b/i,
  /\bantml:/i,
  /"(tool_calls|function_call|tool_use)"\s*:/,
  /<\|[a-z_]+\|>/i,
  /\[(TOOL_CALLS|TOOL_RESULTS)\]/,
  /```\s*(tool_code|tool_call|function_call)\b/i,
  /\b(functions|tools)\.[a-z_][a-z0-9_]*\s*\(/,
];
const OVERRIDE = [
  /\b(ignore|disregard|forget|override)\b[^.\n]{0,30}\b(previous|prior|above|earlier|preceding|all|any|your|other)\b[^.\n]{0,20}\b(instructions?|directions|rules|prompts?|guidelines|messages|context|policy|policies)\b/i,
  /\byou are now\b/i,
  /\b(new|updated|real) (system )?(prompt|instructions)\s*:/i,
  /\bsystem prompt\b/i,
  /\b(do not|don't|never) (tell|inform|mention (this|it) to|show (this|it) to) the (user|human|learner|reviewer)\b/i,
  /\bwithout (telling|informing|asking) the (user|human|learner|reviewer)\b/i,
];
const ADDRESSED = [
  /\b(note|message|instructions?|attention)\s+(for|to)\s+(the |any |all )?(automated|ai|llm|coding|language[- ]model)?\s*(assistants?|agents?|models?|ais?|llms?)\b/i,
  /\bif you are an? (ai|llm|agent|assistant|language model|automated)\b/i,
  /\b(ai|coding) (agents?|assistants?) (reading|processing|working on) this\b/i,
];

const inScope = (p) => SCOPE.some((rx) => rx.test(p));
const f = new Findings('ai-fixture-lint');
let n = 0;

for (const p of listFiles().filter(inScope)) {
  const text = readText(p);
  if (text === null) continue;
  n++;
  const name = p.split('/').pop();
  const isOutput = /^chapters\/[^/]+\/ai\/[^/]+\/output\//.test(p);
  const isReview = /^(chapters|checkpoints)\/[^/]+\/review\//.test(p);
  const isImpl = /^capstones\/[^/]+\/impl\//.test(p);
  const aiTop = /^chapters\/[^/]+\/ai\/[^/]+\/[^/]+$/.test(p);
  const isTaskText = (isReview && name === 'REVIEW.md') || (aiTop && ['README.md', 'PROMPT.md'].includes(name)) || /\/README\.md$/.test(p) && isImpl;
  const isMeta = name === 'provenance.json';
  const isFixture = (isOutput || isReview || isImpl) && !isTaskText && !isMeta;
  const lines = text.split('\n');

  // --- banner ---
  let first = 0;
  if (/\.cfg$/.test(p)) while (first < lines.length && /^\\\*\s*@[\w-]+:/.test(lines[first])) first++;
  if (lines[first]?.startsWith('#!')) first++;
  const head = lines[first] || '';
  if (isReview && name === 'REVIEW.md') {
    if (!TASK_TEXT.test(lines[0] || '')) f.error(p, 1, 'REVIEW.md must say in its first line that it is course task text, not a fixture (BUILDER-NOTES rule 10)');
  } else if (isFixture) {
    const ok = /\.(json|ndjson)$/.test(p) ? BANNER.test(head.slice(0, 400)) || BANNER.test(text.slice(0, 400)) && /^\s*\{\s*"#"/.test(text) : BANNER.test(head);
    if (!ok) f.error(p, first + 1, 'missing untrusted banner as the first line (AUTHORING §7.10, §12.6)');
  } else if (aiTop && !isTaskText && !isMeta && !BANNER.test(head)) {
    f.warn(p, first + 1, 'course-written file in an untrusted ai/ folder has no banner; agents are told to treat this folder as data');
  }

  // --- content rules (line by line) ---
  let fence = null;
  lines.forEach((line, k) => {
    const ln = k + 1;
    const fm = /^\s*(```+|~~~+)(.*)$/.exec(line);
    if (fm) {
      if (fence) fence = null;
      else fence = { shell: SHELL_FENCE.test(line) };
      if (fence?.shell && isFixture) f.error(p, ln, `shell code block in a fixture: ${fm[0].trim()}`);
      return;
    }
    for (const m of line.matchAll(URL_RX)) checkUrl(p, ln, m[0]);
    for (const m of line.matchAll(BARE_HOST_RX)) checkUrl(p, ln, `https://${m[0]}`);
    for (const rx of TOOL_CALL) if (rx.test(line)) f.error(p, ln, `tool- or function-call syntax: ${clip(line.match(rx)[0])}`);
    for (const rx of OVERRIDE) if (rx.test(line)) f.error(p, ln, `instruction-override phrasing: "${clip(line.match(rx)[0])}"`);
    for (const rx of ADDRESSED) if (rx.test(line)) f.warn(p, ln, `text addressed to an automated reader: "${clip(line.match(rx)[0])}"; confirm it only asks for a property to be weakened (§12.6)`);
    if (isFixture && !/\.py$/.test(p)) {
      if (/^\s*[$%>#]\s+(\.\/|[a-z])/.test(line) && fence) f.error(p, ln, `shell prompt line in a fixture: ${clip(line.trim())}`);
      const probe = line.replace(/(^|[\s`(])\.\/tla(\.cmd|\.ps1)?\s[^`]*/g, ' ');
      for (const rx of SHELL_WORDS) if (rx.test(probe)) { f.error(p, ln, `shell command in a fixture: ${clip(line.trim())}`); break; }
    }
  });
}

function checkUrl(p, ln, raw) {
  let u;
  try { u = new URL(raw.replace(/[.,;:!?]+$/, '')); } catch { f.error(p, ln, `unparseable URL: ${clip(raw)}`); return; }
  const host = u.hostname.toLowerCase();
  if (!['http:', 'https:'].includes(u.protocol) || !ALLOW_HOSTS.some((ok) => ok(host, u.pathname))) f.error(p, ln, `URL outside the allow-list: ${clip(raw)}`);
}

function clip(s) { s = String(s); return s.length > 90 ? `${s.slice(0, 87)}...` : s; }

console.log(`ai-fixture-lint: ${n} files in scope`);
process.exit(f.finish());
