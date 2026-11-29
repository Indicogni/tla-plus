#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// SPDX / licence-by-path check (AUTHORING §13.1, NOTICE.md "Licences by path").
//
//   node scripts/ci/spdx-check.mjs
//
// Rules:
//   1. Prose (*.md) and figures (*.svg) are CC-BY-NC-SA-4.0 wherever they live.
//   2. Everything NOTICE.md lists as code is MIT: *.tla, *.cfg, *.py, scripts/**, site/**/*.{mjs,js,css},
//      the shims, tools.lock, wrangler.jsonc, .devcontainer/**, .vscode/**, .github/**, .gitignore, site/templates/**,
//      labs/**/*.json, generated/**, and data and fixture files anywhere (*.json, *.ndjson, *.txt, *.dot).
//   3. A file in a format with comments carries `SPDX-License-Identifier: <id>` in its header:
//      after a shebang, after front matter (and then on the first line after it), after a cfg's
//      `\* @key:` header block, and after an untrusted-fixture banner. The id must match rule 1 or 2.
//   4. Formats without comments (JSON, NDJSON, TXT, DOT) are licensed by path alone; they must
//      sit under a path NOTICE.md licenses, or the check warns.
//   5. LICENSE and LICENSE-TEXT are the licence texts themselves.

import { listFiles, readText, Findings } from './lib.mjs';

const MIT = 'MIT';
const CC = 'CC-BY-NC-SA-4.0';
const KNOWN = new Set([MIT, CC]);
const SHIMS = new Set(['tla', 'tla.ps1', 'tla.cmd']);
const EXEMPT = new Set(['LICENSE', 'LICENSE-TEXT']);
const NO_COMMENTS = /\.(json|ndjson|txt|dot)$/;
// Third-party package manifests that npm writes; their format has no comments.
const MANIFEST = /(^|\/)package(-lock)?\.json$/;

/** The licence NOTICE.md assigns to a path, or null when no rule covers it. */
export function licenceFor(p) {
  if (/\.(md|svg)$/.test(p)) return CC;
  if (/\.(tla|cfg|py)$/.test(p)) return MIT;
  if (SHIMS.has(p) || p === 'tools.lock' || p === 'wrangler.jsonc') return MIT;
  if (/^(scripts|\.devcontainer|\.vscode|\.github|generated)\//.test(p)) return MIT;
  if (/^site\/.*\.(mjs|js|css)$/.test(p)) return MIT;
  if (/^labs\/.*\.json$/.test(p)) return MIT;
  if (p === '.gitignore' || /^site\/templates\//.test(p)) return MIT;
  if (/\.(json|ndjson|txt|dot)$/.test(p)) return MIT;
  return null;
}

/** The header region: lines after shebang, front matter, cfg @-headers and banners. */
function headerInfo(text, p) {
  const lines = text.split('\n');
  let i = 0;
  let afterFrontMatter = null;
  if (lines[0]?.startsWith('#!')) i = 1;
  if (lines[0] === '---' && /\.md$/.test(p)) {
    const end = lines.indexOf('---', 1);
    if (end > 0) { i = end + 1; afterFrontMatter = i; }
  }
  if (/\.cfg$/.test(p)) while (i < lines.length && /^\\\*\s*@[\w-]+:/.test(lines[i])) i++;
  const window = lines.slice(i, i + 8);
  let found = null;
  window.forEach((l, k) => {
    const m = /SPDX-License-Identifier:\s*([A-Za-z0-9.+-]+)/.exec(l);
    if (m && !found) found = { id: m[1], line: i + k + 1 };
  });
  return { found, afterFrontMatter, lines };
}

const f = new Findings('spdx-check');
let checked = 0;
for (const p of listFiles()) {
  if (EXEMPT.has(p)) continue;
  const want = licenceFor(p);
  if (NO_COMMENTS.test(p) || MANIFEST.test(p)) {
    if (!want && !MANIFEST.test(p)) f.warn(p, 0, 'no licence by path in NOTICE.md covers this file, and its format cannot carry an SPDX header');
    continue;
  }
  const text = readText(p);
  if (text === null) continue;
  checked++;
  const { found, afterFrontMatter, lines } = headerInfo(text, p);
  if (!found) {
    // Anywhere further down counts as misplaced, not missing.
    const later = lines.findIndex((l) => /SPDX-License-Identifier:/.test(l));
    if (later >= 0) f.error(p, later + 1, 'SPDX header is not in the file header (AUTHORING §13.1)');
    else f.error(p, 1, `missing SPDX header${want ? ` (expected ${want})` : ''}`);
    continue;
  }
  if (!KNOWN.has(found.id)) f.error(p, found.line, `unknown licence "${found.id}"; the course uses ${MIT} and ${CC} only`);
  else if (want && found.id !== want) f.error(p, found.line, `licence is ${found.id} but NOTICE.md assigns ${want} to this path`);
  else if (!want) f.warn(p, found.line, `no licence-by-path rule in NOTICE.md covers this file (it declares ${found.id})`);
  if (afterFrontMatter !== null) {
    const next = lines.slice(afterFrontMatter).findIndex((l) => l.trim() !== '');
    if (next >= 0 && afterFrontMatter + next + 1 !== found.line) f.error(p, found.line, 'front-matter files put the SPDX comment right after the front matter (AUTHORING §13.1)');
  }
}
console.log(`spdx-check: ${checked} files with headers`);
process.exit(f.finish());
