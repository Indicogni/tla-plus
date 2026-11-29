#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Regenerates the site-build fixture's generated data from real TLC runs on
// the pinned jar, so every number the fixture lesson shows came from TLC.
// The real course gets these files from `./tla facts` and `./tla labs`; this
// script exists only because the fixture lives outside chapters/.
//
//   TLA_JAVA=/path/to/java node site/test-fixtures/regen.mjs
//
// Writes, under site/test-fixtures/course/: generated/facts.json,
// generated/out/<key>.txt, generated/traces/<key>.json,
// labs/data/trace-theater/<key>.json and site/course.json.

import { spawnSync } from 'node:child_process';
import { readFileSync, writeFileSync, mkdirSync, rmSync, existsSync } from 'node:fs';
import { join, dirname, resolve, basename } from 'node:path';
import { fileURLToPath } from 'node:url';
import { createHash } from 'node:crypto';
import { convert, checkBudget } from '../lib/labgen.mjs';
import { formatTlcJson, parseState, formatValue } from '../lib/tla-value.mjs';

const HERE = dirname(fileURLToPath(import.meta.url));
const REPO = resolve(HERE, '..', '..');
const FIX = join(HERE, 'course');
const JAR = process.env.TLA_JAR || join(REPO, '.tools', 'tla2tools.jar');
const JAVA = process.env.TLA_JAVA || 'java';
const OUTDIR = join(FIX, '.tla-out');
const CH = '98-fixture-every-directive';
const LESSON = '98-01';

const jarSha = createHash('sha256').update(readFileSync(JAR)).digest('hex');
const write = (p, s) => { mkdirSync(dirname(p), { recursive: true }); writeFileSync(p, s); };

function tlc(cfgRel, { dot } = {}) {
  const cfg = join(FIX, 'chapters', cfgRel);
  const dir = dirname(cfg);
  const module = basename(cfg).split('.')[0];
  const key = cfgRel.replace(/\.cfg$/, '');
  const tag = key.replace(/[^\w.-]/g, '_');
  const trace = join(OUTDIR, `${tag}.trace.json`);
  const args = ['-XX:+UseParallelGC', '-cp', JAR, 'tlc2.TLC', '-workers', '1', '-fp', '7', '-seed', '1', '-noGenerateSpecTE',
    '-metadir', join(OUTDIR, 'states', tag), '-dumpTrace', 'json', trace];
  if (dot) args.push('-dump', 'dot,actionlabels', join(OUTDIR, `${tag}.dot`));
  args.push('-config', basename(cfg), module);
  const r = spawnSync(JAVA, args, { cwd: dir, encoding: 'utf8' });
  const out = r.stdout + r.stderr;
  const num = (rx) => { const m = rx.exec(out); return m ? Number(m[1].replace(/,/g, '')) : null; };
  const violated = /Error: Invariant (\w+) is violated\./.exec(out)?.[1] || /Error: Temporal property (\w+) was violated\./.exec(out)?.[1] || null;
  const verdict = /Model checking completed\. No error has been found\./.test(out) ? 'pass'
    : /Error: Invariant \w+ is violated/.test(out) ? 'violation' : /Temporal property/.test(out) ? 'property' : /Deadlock reached/.test(out) ? 'deadlock' : 'error';
  const traceStates = (out.match(/^State \d+:/gm) || []).length || null;
  const fact = {
    verdict, violated,
    distinct: num(/([\d,]+) distinct states found/), generated: num(/([\d,]+) states generated/), depth: num(/depth of the complete state graph search is (\d+)/),
    trace_states: traceStates, trace_steps: traceStates ? traceStates - 1 : null,
  };
  const tj = existsSync(trace) ? JSON.parse(readFileSync(trace, 'utf8')) : null;
  const consts = [...readFileSync(cfg, 'utf8').matchAll(/^CONSTANTS?\s+(.*)$/gm)].map((m) => m[1].trim().replace(/\s*=\s*/g, '=').replace(/\s{2,}/g, ', ')).join(', ');
  // Abridged output in the engine's format (AUTHORING.md §8.5).
  const lines = [`${LESSON}  ${basename(cfg)}${consts ? `  (${consts})` : ''}`, 'parse ok'];
  if (verdict === 'violation') lines.push(`model check: invariant ${violated} violated; trace has ${fact.trace_states} states (${fact.trace_steps} steps); ${fact.distinct} distinct states`);
  else if (verdict === 'pass') lines.push(`model check: no violation found; ${fact.distinct} distinct states, depth ${fact.depth}`);
  else lines.push(`model check: ${verdict}`);
  if (tj?.counterexample) {
    lines.push('trace (changed variables only; --full shows all):');
    let prev = null;
    tj.counterexample.state.forEach(([i, st], k) => {
      const act = k ? tj.counterexample.action[k - 1][1].name : 'Init';
      const ch = Object.keys(st).filter((v) => !prev || formatTlcJson(prev[v]) !== formatTlcJson(st[v]))
        .map((v) => (prev ? `${v}: ${formatTlcJson(prev[v])} -> ${formatTlcJson(st[v])}` : `${v} = ${formatTlcJson(st[v])}`)).join(', ');
      lines.push(`  ${String(i).padEnd(2)} ${act.padEnd(11)} ${ch}`);
      prev = st;
    });
  }
  lines.push(`raw log: .tla-out/${LESSON}.log`);
  // The engine's trace schema (scripts/Tla.java traceJson), parsed from TLC's own text trace.
  let engineTrace = null;
  const blocks = [...out.matchAll(/^State (\d+): (?:<(\w+)[^>\n]*>|(Stuttering))\n((?:\/\\ .*\n|[ \t]+\S.*\n|\w+ = .*\n)*)/gm)];
  if (blocks.length) {
    const states = blocks.filter((b) => !b[3]).map((b) => {
      const v = parseState(b[4]);
      return { n: Number(b[1]), action: b[2] === 'Initial' ? 'Initial predicate' : b[2], v, text: Object.fromEntries(Object.entries(v).map(([k2, x]) => [k2, formatValue(x)])) };
    });
    const back = /^Back to state (\d+): <(\w+)/m.exec(out);
    engineTrace = { v: 1, key, id: LESSON, jar: jarSha.slice(0, 8), verdict: { kind: verdict, name: violated }, vars: tj?.vars || Object.keys(states[0].v),
      states, loopTo: back ? Number(back[1]) : null, loopAction: back ? back[2] : null, stutter: blocks.some((b) => b[3]) };
  }
  return { key, fact, outText: lines.join('\n') + '\n', trace: tj, engineTrace, dot: dot ? readFileSync(join(OUTDIR, `${tag}.dot`), 'utf8') : null, raw: out };
}

rmSync(OUTDIR, { recursive: true, force: true });
mkdirSync(OUTDIR, { recursive: true });
const runs = [tlc(`${CH}/specs/TeaTimer.cfg`, { dot: true }), tlc(`${CH}/specs/TeaTimer.ok.cfg`)];
const facts = {};
for (const r of runs) {
  facts[r.key] = r.fact;
  write(join(FIX, 'generated', 'out', `${r.key}.txt`), r.outText);
  if (r.engineTrace) write(join(FIX, 'generated', 'traces', `${r.key}.json`), JSON.stringify(r.engineTrace, null, 2) + '\n');
  if (process.env.GOLDEN && r.dot) { write(join(HERE, '..', 'test', 'golden', 'teatimer.dot'), r.dot); write(join(HERE, '..', 'test', 'golden', 'teatimer.trace.json'), JSON.stringify(r.trace) + '\n'); }
}
write(join(FIX, 'generated', 'facts.json'), JSON.stringify(facts, null, 2) + '\n');
const v = runs[0];
const lab = convert({
  lab: 'trace-theater', key: v.key, variant: 'base', jar: jarSha.slice(0, 8), dot: v.dot, trace: v.trace,
  verdict: { kind: 'invariant', name: v.fact.violated, holds: false },
});
const { problems } = checkBudget(lab);
if (problems.length) throw new Error(problems.join('; '));
write(join(FIX, 'labs', 'data', 'trace-theater', `${v.key}.json`), JSON.stringify(lab) + '\n');

// The fixture's course config: the real one plus the fixture chapter.
const cfg = JSON.parse(readFileSync(join(REPO, 'site', 'course.json'), 'utf8'));
cfg.chapters.push({ n: '98', dir: CH, title: 'Fixture: every directive', part: 'I' });
cfg.essentials.lessons.push(LESSON);
cfg.milestones['9'] = '98-02';
cfg.lying_chapters.push('98');
cfg.doesnt_buy_chapters.push('98');
write(join(FIX, 'site', 'course.json'), JSON.stringify(cfg, null, 2) + '\n');

rmSync(OUTDIR, { recursive: true, force: true });
for (const r of runs) console.log(`${r.key}: ${JSON.stringify(r.fact)}`);
console.log(`lab: ${lab.states.length} states, ${lab.edges.length} edges, trace ${lab.trace?.join(' ')}`);
