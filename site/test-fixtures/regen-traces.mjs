#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Regenerates Trace Theater's parser corpus from real TLC runs on the pinned
// jar: for every cfg in site/test-fixtures/trace-corpus/, TLC's plain console
// output, its -tool output and its -dumpTrace json file. The parser tests and
// the fuzzer (site/test/fuzz-trace.mjs) start from these files.
//
//   TLA_JAVA=/path/to/java node site/test-fixtures/regen-traces.mjs
//
// Writes site/test/golden/traces/<variant>.txt, <variant>.tool.txt and
// <variant>.json, plus <variant>.dot (the state graph) for a cfg with an
// ALIAS. Machine details (paths, pid, cores, dates) are removed, so the files
// are the same on every machine and carry no local paths.

import { spawnSync } from 'node:child_process';
import { readFileSync, writeFileSync, mkdirSync, rmSync, readdirSync, existsSync, cpSync, mkdtempSync } from 'node:fs';
import { join, dirname, resolve } from 'node:path';
import { tmpdir } from 'node:os';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const REPO = resolve(HERE, '..', '..');
const SRC = join(HERE, 'trace-corpus');
const OUT = join(REPO, 'site', 'test', 'golden', 'traces');
const JAR = process.env.TLA_JAR || join(REPO, '.tools', 'tla2tools.jar');
const JAVA = process.env.TLA_JAVA || 'java';

/** Remove everything that depends on the machine or the moment. */
function scrub(text) {
  return text
    .replace(/\r\n?/g, '\n')
    .replace(/^(Parsing file )\S*?([^/\\\s]+\.tla)(?: \(.*\))?$/gm, '$1$2')
    .replace(/^Running (breadth-first search|depth-first search|Random simulation)[^\n]*$/gm, 'Running $1 Model-Checking (machine details removed)')
    .replace(/\d{4}-\d\d-\d\d \d\d:\d\d:\d\d/g, 'YYYY-MM-DD hh:mm:ss')
    .replace(/(Finished in )\S+/g, '$1..')
    .replace(/^.*-XX:\+UseParallelGC.*$/gm, '')
    .replace(/\n{3,}/g, '\n\n');
}

const cfgs = readdirSync(SRC).filter((f) => f.endsWith('.cfg')).sort();
mkdirSync(OUT, { recursive: true });
const work = mkdtempSync(join(tmpdir(), 'trace-corpus-'));
try {
  for (const cfg of cfgs) {
    const variant = cfg.split('.').slice(1, -1).join('.') || 'base';
    const module = cfg.split('.')[0];
    const dir = join(work, variant);
    cpSync(SRC, dir, { recursive: true });
    const base = ['-XX:+UseParallelGC', '-cp', JAR, 'tlc2.TLC', '-workers', '1', '-fp', '7', '-seed', '1', '-noGenerateSpecTE', '-cleanup', '-config', cfg];
    const plain = spawnSync(JAVA, [...base, '-dumpTrace', 'json', 'trace.json', module], { cwd: dir, encoding: 'utf8' });
    const tool = spawnSync(JAVA, [...base, '-tool', module], { cwd: dir, encoding: 'utf8' });
    const files = {
      [`${variant}.txt`]: scrub(plain.stdout + plain.stderr),
      [`${variant}.tool.txt`]: scrub(tool.stdout + tool.stderr),
    };
    if (existsSync(join(dir, 'trace.json'))) files[`${variant}.json`] = readFileSync(join(dir, 'trace.json'), 'utf8').trim() + '\n';
    if (/^ALIAS\b/m.test(readFileSync(join(SRC, cfg), 'utf8'))) {
      // A cfg with an ALIAS is lab data: dump the state graph the way `./tla labs` does.
      const r = spawnSync(JAVA, [...base, '-dump', 'dot,actionlabels', 'states.dot', module], { cwd: dir, encoding: 'utf8' });
      const dot = ['states.dot', 'states.dot.dot'].map((f) => join(dir, f)).find(existsSync);
      if (!dot) throw new Error(`${cfg}: TLC wrote no dot dump\n${r.stdout}${r.stderr}`);
      files[`${variant}.dot`] = readFileSync(dot, 'utf8');
    }
    for (const [name, text] of Object.entries(files)) {
      if (/\/home\/|\/tmp\/|\/Users\/|[A-Z]:\\/.test(text)) throw new Error(`${name} still holds a local path`);
      writeFileSync(join(OUT, name), text);
    }
    const headers = (files[`${variant}.txt`].match(/^State \d+:/gm) || []).length;
    console.log(`${variant}: ${headers} state headers, ${Object.keys(files).join(', ')}`);
  }
} finally {
  rmSync(work, { recursive: true, force: true });
}
