#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// GAP regions and the solution overlay rule (AUTHORING §7.5), as a fast lint for integrity.yml.
// `./tla check --all` (specs.yml) applies the same rule inside the engine; this is a second,
// independent implementation that needs no Java, so a broken starter fails in seconds.
//
//   node scripts/ci/gap-check.mjs
//
// For every committed .tla and .cfg under chapters/, checkpoints/, capstones/, drills/:
//   - region markers are well formed: ids unique per file, never nested, every region closed,
//     no `\* GAP` placeholder outside a region, no region inside a PlusCal translation block;
// For every solutions/<path> whose <path> starter has GAP regions:
//   - outside the regions the solution equals the starter line for line (line endings normalised,
//     the PlusCal translation block excluded, a cfg's leading `\* @key:` header excluded);
//   - the region marker lines are kept and no `\* GAP` placeholder is left.
// Every starter .tla with regions must have a solution file.

import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT, listFiles, Findings } from './lib.mjs';

const OPEN = /^\s*\\\*\s*>>>\s*GAP\s+(g\d+)\s*\(([a-z-]+)\):\s*(.+)$/;
const CLOSE = /^\s*\\\*\s*<<<\s*GAP\s+(g\d+)\s*$/;
const MARKER = /\\\*\s*GAP\s*$/;
const HEADER = /^\\\*\s*@([a-z-]+):\s*(.*?)\s*$/;
const f = new Findings('gap-check');

const split = (s) => { const l = s.replace(/\r\n/g, '\n').split('\n'); if (l.length && l[l.length - 1] === '') l.pop(); return l; };
function withoutTranslation(lines) {
  const out = [];
  let inside = false;
  for (const l of lines) {
    if (l.trim().startsWith('\\* BEGIN TRANSLATION')) { inside = true; continue; }
    if (l.trim().startsWith('\\* END TRANSLATION')) { inside = false; continue; }
    if (!inside) out.push(l);
  }
  return out;
}

/** Regions as {id, open, close}; throws {line, msg} on malformed markers. */
function scan(lines) {
  const regions = [];
  const ids = new Set();
  let open = -1, id = null;
  lines.forEach((line, i) => {
    const o = OPEN.exec(line), c = CLOSE.exec(line);
    if (o) {
      if (open >= 0) throw { line: i + 1, msg: `GAP ${o[1]} opens inside GAP ${id} (regions never nest)` };
      if (ids.has(o[1])) throw { line: i + 1, msg: `GAP id ${o[1]} is used twice` };
      ids.add(o[1]); id = o[1]; open = i;
    } else if (c) {
      if (open < 0) throw { line: i + 1, msg: `GAP ${c[1]} closes but was never opened` };
      if (c[1] !== id) throw { line: i + 1, msg: `closes GAP ${c[1]} but GAP ${id} is open` };
      regions.push({ id, open, close: i });
      open = -1;
    } else if (MARKER.test(line) && open < 0) {
      throw { line: i + 1, msg: 'a `\\* GAP` placeholder outside any GAP region' };
    }
  });
  if (open >= 0) throw { line: open + 1, msg: `GAP ${id} is never closed` };
  return regions;
}

function overlay(name, starterText, solutionText) {
  let st = withoutTranslation(split(starterText));
  let so = withoutTranslation(split(solutionText));
  let offset = 0;
  if (name.endsWith('.cfg')) {
    let hs = 0, ho = 0;
    while (hs < st.length && HEADER.test(st[hs])) hs++;
    while (ho < so.length && HEADER.test(so[ho])) ho++;
    st = st.slice(hs); so = so.slice(ho); offset = ho;
  }
  const problems = [];
  so.forEach((l, i) => { if (MARKER.test(l)) problems.push([i + 1 + offset, 'the solution still has a `\\* GAP` placeholder']); });
  const regions = scan(st);
  if (!regions.length) return problems;
  const segments = [];
  let from = 0;
  for (const r of regions) { segments.push(st.slice(from, r.open + 1)); from = r.close; }
  segments.push(st.slice(from));
  let pos = 0;
  for (let s = 0; s < segments.length; s++) {
    const seg = segments[s];
    if (s > 0) {
      const found = so.indexOf(seg[0], pos);
      if (found < 0) { problems.push([0, `the solution lost the line \`${seg[0].trim()}\``]); return problems; }
      pos = found;
    }
    for (let j = 0; j < seg.length; j++) {
      if (pos + j >= so.length || so[pos + j] !== seg[j]) {
        problems.push([pos + j + 1 + offset, `differs from the starter outside a GAP region (starter has \`${seg[j].trim()}\`)`]);
        return problems;
      }
    }
    pos += seg.length;
  }
  if (pos !== so.length) problems.push([0, "the solution has extra lines after the starter's last line"]);
  return problems;
}

const files = listFiles().filter((p) => /\.(tla|cfg)$/.test(p));
const fileSet = new Set(files);
let starters = 0, pairs = 0;
for (const p of files) {
  if (!/^(chapters|checkpoints|capstones|drills)\//.test(p)) continue;
  const text = readFileSync(join(ROOT, p), 'utf8');
  const all = split(text);
  // Regions inside the translation block are forbidden.
  let inside = false;
  all.forEach((l, i) => {
    if (l.trim().startsWith('\\* BEGIN TRANSLATION')) inside = true;
    else if (l.trim().startsWith('\\* END TRANSLATION')) inside = false;
    else if (inside && (OPEN.test(l) || CLOSE.test(l) || MARKER.test(l))) f.error(p, i + 1, 'GAP markers inside the PlusCal translation block (§7.5)');
  });
  let regions;
  try { regions = scan(withoutTranslation(all)); } catch (e) { f.error(p, e.line, e.msg); continue; }
  if (!regions.length) continue;
  starters++;
  const sol = `solutions/${p}`;
  if (!fileSet.has(sol) && !existsSync(join(ROOT, sol))) {
    if (p.endsWith('.tla')) f.error(p, regions[0].open + 1, `starter has GAP regions but there is no ${sol}`);
    continue;
  }
  pairs++;
  let problems;
  try { problems = overlay(p, text, readFileSync(join(ROOT, sol), 'utf8')); } catch (e) { f.error(p, e.line, e.msg); continue; }
  for (const [line, msg] of problems) f.error(sol, line, msg);
}
console.log(`gap-check: ${starters} files with GAP regions, ${pairs} starter/solution pairs`);
process.exit(f.finish());
