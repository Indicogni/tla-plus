#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// PlusCal re-translation check (AUTHORING §7.5, §10 specs.yml). Every committed PlusCal module is
// translated again with the pinned jar's `pcal.trans -nocfg` in a scratch copy, and the result
// must equal the committed file byte for byte (after normalising line endings). A difference
// means the committed translation is stale or hand-edited.
//
//   node scripts/ci/pluscal-check.mjs [--shard NN|checkpoints|capstones|drills] [--jobs 4]
//
// Needs TLA_JAVA (or java on PATH) and .tools/tla2tools.jar (scripts/get-tools.sh); the jar's
// SHA-256 is checked against tools.lock first, as the engine does.

import { execFile } from 'node:child_process';
import { createHash } from 'node:crypto';
import { mkdtempSync, mkdirSync, readFileSync, writeFileSync, rmSync, existsSync } from 'node:fs';
import { join, basename } from 'node:path';
import { tmpdir } from 'node:os';
import { promisify } from 'node:util';
import { ROOT, listFiles, readText, Findings, args } from './lib.mjs';

const run = promisify(execFile);
const a = args();
const f = new Findings('pluscal-check');
const java = process.env.TLA_JAVA || 'java';
const jar = process.env.TLA_JAR || join(ROOT, '.tools/tla2tools.jar');

const lock = readFileSync(join(ROOT, 'tools.lock'), 'utf8');
const want = /^tla2tools\.sha256\s*=\s*(\S+)/m.exec(lock)?.[1];
if (!existsSync(jar)) { console.error(`pluscal-check: no jar at ${jar}; run scripts/get-tools.sh`); process.exit(2); }
const got = createHash('sha256').update(readFileSync(jar)).digest('hex');
if (got !== want) { console.error(`pluscal-check: jar SHA-256 ${got} does not match tools.lock ${want}`); process.exit(2); }

const shard = a.opt('shard');
const inShard = (p) => {
  if (!shard) return /^(chapters|checkpoints|capstones|drills|solutions)\//.test(p);
  if (/^\d\d$/.test(shard)) return p.startsWith(`chapters/${shard}-`) || p.startsWith(`solutions/chapters/${shard}-`);
  return p.startsWith(`${shard}/`) || p.startsWith(`solutions/${shard}/`);
};
const PCAL = /\(\*[\s\S]*?--(?:fair\s+)?algorithm\b[\s\S]*?\*\)/;
const targets = listFiles().filter((p) => p.endsWith('.tla') && inShard(p)).filter((p) => {
  const t = readText(p);
  return t && PCAL.test(t) && /\\\*\s*BEGIN TRANSLATION/.test(t);
});

const work = mkdtempSync(join(tmpdir(), 'pcal-check-'));
let next = 0, same = 0, expected = 0;

/** A module whose cfg declares `@expect: parse-error` is meant not to translate (e.g. a missing label). */
function expectsParseError(p) {
  const dir = p.slice(0, p.lastIndexOf('/'));
  const mod = basename(p, '.tla');
  return listFiles().some((c) => c.startsWith(`${dir}/`) && !c.slice(dir.length + 1).includes('/') && c.endsWith('.cfg') &&
    basename(c).split('.')[0] === mod && /^\\\*\s*@expect:\s*parse-error\b/m.test(readText(c) || ''));
}
async function worker() {
  while (next < targets.length) {
    const p = targets[next++];
    const dir = join(work, String(next));
    mkdirSync(dir);
    const name = basename(p);
    const original = readFileSync(join(ROOT, p), 'utf8').replace(/\r\n?/g, '\n');
    writeFileSync(join(dir, name), original);
    try {
      await run(java, ['-cp', jar, 'pcal.trans', '-nocfg', name], { cwd: dir, timeout: 60000, maxBuffer: 1 << 24 });
    } catch (e) {
      if (expectsParseError(p)) { expected++; continue; }
      const msg = `${e.stdout || ''}${e.stderr || ''}`.split('\n').filter((l) => /error|unexpected|expected/i.test(l)).slice(0, 2).join(' / ');
      f.error(p, 0, `pcal.trans failed: ${msg || e.message.split('\n')[0]}`);
      continue;
    }
    const fresh = readFileSync(join(dir, name), 'utf8').replace(/\r\n?/g, '\n');
    if (fresh === original) { same++; continue; }
    const ol = original.split('\n'), nl = fresh.split('\n');
    let k = 0;
    while (k < ol.length && k < nl.length && ol[k] === nl[k]) k++;
    f.error(p, k + 1, `committed translation differs from pcal.trans output (first difference at line ${k + 1}: committed "${(ol[k] ?? '<end>').trim().slice(0, 60)}", fresh "${(nl[k] ?? '<end>').trim().slice(0, 60)}")`);
  }
}
await Promise.all(Array.from({ length: Number(a.opt('jobs', '4')) }, worker));
rmSync(work, { recursive: true, force: true });
console.log(`pluscal-check: ${targets.length} PlusCal modules${shard ? ` in shard ${shard}` : ''}, ${same} translations match, ${expected} fail to translate as their cfg expects`);
process.exit(f.finish());
