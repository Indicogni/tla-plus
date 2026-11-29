#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Fuzzer for Trace Theater's parser (site/lib/trace-parse.mjs, AUTHORING.md §9.4).
//
//   node site/test/fuzz-trace.mjs [--iterations 5000] [--seed 1]
//
// Starts from the real TLC outputs in site/test/golden/traces/ (plain, -tool and
// -dumpTrace json) and mutates them: flipped and deleted characters, spliced
// files, truncation, hostile tokens (deep nesting, huge intervals, __proto__,
// control characters, very long lines) and random JSON. For every input it
// checks that the parser
//   - returns { ok: true, ... } or { ok: false, error } and never throws;
//   - returns only plain, cloneable data in the documented shape;
//   - finishes quickly (no catastrophic backtracking or runaway expansion);
//   - never touches Object.prototype.
// Exit code 1 on the first failure, with a reproducer written to stderr.

import { readFileSync, readdirSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { performance } from 'node:perf_hooks';
import { parseTrace, show, MAX_BYTES, MAX_STEPS, MAX_VARS } from '../lib/trace-parse.mjs';

const HERE = dirname(fileURLToPath(import.meta.url));
const CORPUS_DIR = join(HERE, 'golden', 'traces');
const TIME_LIMIT_MS = 1500;

export function corpus() {
  return readdirSync(CORPUS_DIR).filter((f) => !f.endsWith('.dot')).sort().map((f) => ({ name: f, text: readFileSync(join(CORPUS_DIR, f), 'utf8') }));
}

const HOSTILE = [
  '<<'.repeat(400), '{'.repeat(400), '['.repeat(400), '('.repeat(400),
  '1..999999999', '-5..5', '0..10001', '"unterminated', '\\', '\u0000', '\r', '\r\n', ' ', '﻿',
  '__proto__', 'constructor', 'prototype', '[__proto__ |-> 1]', '/\\ __proto__ = [polluted |-> TRUE]',
  '{"__proto__": {"polluted": true}}', 'State 1: <Initial predicate>\n', 'Back to state 1: <X line 1, col 1 to line 1, col 2 of module M>\n',
  '1: Back to state: <A>\n', 'State 2: Stuttering\n', '@!@!@STARTMSG 2217:4 @!@!@\n', '@!@!@ENDMSG 2217 @!@!@\n',
  '/\\ x = ', ' :> ', ' @@ ', '|->', '<<>>', '{}', 'TRUE', 'NaN', '1e999', '-0', '99999999999999999999999',
  'x'.repeat(5000), ' '.repeat(3000), '\n'.repeat(500), 'é∧∨→', '<script>alert(1)</script>', '"></span><img src=x onerror=alert(1)>',
];

function rng(seed) {
  let s = (seed >>> 0) || 1;
  return (n) => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s % n; };
}

function randomJson(r, d = 0) {
  const k = d > 6 ? r(4) : r(8);
  switch (k) {
    case 0: return r(2000) - 1000;
    case 1: return r(2) === 0;
    case 2: return HOSTILE[r(HOSTILE.length)].slice(0, 40);
    case 3: return null;
    case 4: return Array.from({ length: r(5) }, () => randomJson(r, d + 1));
    default: {
      const o = {};
      const keys = ['counterexample', 'state', 'action', 'vars', 'v', 'states', 'n', 'text', 'trace', 'edges', 'loopTo', 'stutter', 'verdict', 'id', 'from', 'to', 'name', 'context', 'parameters', 'mv', 'set', 'seq', 'rec', 'fn', 'raw', '__proto__', 'x'];
      for (let i = r(6); i > 0; i--) Object.defineProperty(o, keys[r(keys.length)], { value: randomJson(r, d + 1), enumerable: true, writable: true, configurable: true });
      if (d === 0 && r(3) === 0) o.v = 1;
      return o;
    }
  }
}

function mutate(r, files) {
  const base = files[r(files.length)].text;
  let t = base;
  const ops = 1 + r(6);
  for (let i = 0; i < ops; i++) {
    const at = r(t.length + 1);
    switch (r(9)) {
      case 0: t = t.slice(0, at) + String.fromCharCode(r(0x2100)) + t.slice(at + 1); break; // replace a character
      case 1: t = t.slice(0, at) + t.slice(at + 1 + r(40)); break;                          // delete a run
      case 2: t = t.slice(0, at) + HOSTILE[r(HOSTILE.length)] + t.slice(at); break;          // insert a hostile token
      case 3: t = t.slice(0, at); break;                                                   // truncate
      case 4: { const o = files[r(files.length)].text; const j = r(o.length + 1); t = t.slice(0, at) + o.slice(j, j + r(800)); break; } // splice
      case 5: { const j = r(t.length + 1); t = t.slice(0, at) + t.slice(at, at + r(200)).repeat(1 + r(20)) + t.slice(j); break; } // duplicate
      case 6: t = t.replace(/\d+/, String(r(1e6))); break;                                 // renumber
      case 7: t = t.split('\n').sort(() => r(3) - 1).join('\n'); break;                    // shuffle lines
      default: t = t.replace(/State (\d+)/g, (m, n) => (r(4) ? m : `State ${Number(n) + r(3) - 1}`)); break;
    }
  }
  return t;
}

function isEncoded(v, d = 0) {
  if (d > 400) return false;
  if (v === null) return true; // a variable absent from a state
  if (typeof v === 'number') return Number.isFinite(v);
  if (typeof v === 'string' || typeof v === 'boolean') return true;
  if (typeof v !== 'object' || Array.isArray(v)) return false;
  const k = Object.keys(v);
  if (k.length !== 1) return false;
  const x = v[k[0]];
  switch (k[0]) {
    case 'mv': case 'raw': return typeof x === 'string';
    case 'set': case 'seq': return Array.isArray(x) && x.every((y) => y !== null && isEncoded(y, d + 1));
    case 'rec': return x !== null && typeof x === 'object' && !Array.isArray(x) && Object.values(x).every((y) => y !== null && isEncoded(y, d + 1));
    case 'fn': return Array.isArray(x) && x.every((p) => Array.isArray(p) && p.length === 2 && p[0] !== null && p[1] !== null && isEncoded(p[0], d + 1) && isEncoded(p[1], d + 1));
    default: return false;
  }
}

/** Throws with a description when the parser's result for `input` breaks a rule. */
export function checkOne(input) {
  const t0 = performance.now();
  let out;
  try { out = parseTrace(input); } catch (e) { throw new Error(`parseTrace threw: ${e && e.stack}`); }
  const ms = performance.now() - t0;
  if (ms > TIME_LIMIT_MS) throw new Error(`took ${ms.toFixed(0)} ms (limit ${TIME_LIMIT_MS})`);
  if (({}).polluted !== undefined || Object.prototype.polluted !== undefined) throw new Error('Object.prototype was polluted');
  if (!out || typeof out !== 'object' || typeof out.ok !== 'boolean') throw new Error('result has no boolean ok');
  structuredClone(out); // must be cloneable, since it crosses the Worker boundary
  JSON.stringify(out);
  if (!out.ok) {
    if (typeof out.error !== 'string' || !out.error) throw new Error('failure without an error message');
    return out;
  }
  if (!Array.isArray(out.vars) || out.vars.length > MAX_VARS || !out.vars.every((v) => typeof v === 'string')) throw new Error('bad vars');
  if (new Set(out.vars).size !== out.vars.length) throw new Error('duplicate variable names');
  if (!Array.isArray(out.steps) || !out.steps.length || out.steps.length > MAX_STEPS) throw new Error('bad steps');
  for (const s of out.steps) {
    if (typeof s.action !== 'string' || !Number.isFinite(s.n)) throw new Error('bad step header');
    if (!Array.isArray(s.vals) || s.vals.length !== out.vars.length) throw new Error('vals not aligned with vars');
    for (const v of s.vals) { if (!isEncoded(v)) throw new Error(`not an encoded value: ${JSON.stringify(v).slice(0, 120)}`); show(v); }
  }
  if (out.loop !== null && !(out.loop.stutter === true || (Number.isFinite(out.loop.to) && typeof out.loop.action === 'string'))) throw new Error('bad loop');
  if (out.verdict !== null && (typeof out.verdict.kind !== 'string' || typeof out.verdict.name !== 'string')) throw new Error('bad verdict');
  if (!Array.isArray(out.notes) || !out.notes.every((n) => typeof n === 'string')) throw new Error('bad notes');
  return out;
}

export function fuzz({ iterations = 3000, seed = 1, log = () => {} } = {}) {
  const files = corpus();
  const r = rng(seed);
  let ok = 0, failed = 0;
  // The corpus itself must parse (marks.* is a passing run: no trace, by design).
  for (const f of files) { const out = checkOne(f.text); if (!out.ok && !f.name.startsWith('marks.')) throw new Error(`corpus file ${f.name} does not parse: ${out.error}`); }
  // Fixed edge cases.
  for (const s of ['', ' ', '{', '[]', 'null', '{"counterexample":null}', '{"v":1,"states":[]}', '{"states":[],"edges":[]}', ...HOSTILE]) checkOne(s);
  checkOne('x'.repeat(MAX_BYTES + 1));
  checkOne(JSON.stringify({ v: 1, states: [{ n: 1, v: { ['__proto__']: { rec: { polluted: true } } } }] }));
  checkOne('['.repeat(200000));
  // Long lines that would make a backtracking regex quadratic (each must stay under the time limit).
  checkOne(`State 1: <a${' '.repeat(2000000)}x>\n/\\ x = 1\n`);
  checkOne(`Action property A ${' '.repeat(1000)}`.repeat(4000));
  checkOne(`State 1: <Initial predicate>\n/\\ x = ${'<<'.repeat(100000)}`);
  checkOne(`State 1: <Initial predicate>\n/\\ x = {${'1, '.repeat(400000)}1}\n`);
  checkOne(`State 1: <Initial predicate>\n${'/\\ x = 1\n'.repeat(300000)}`);
  checkOne(Array.from({ length: 12000 }, (_, k) => `State ${k + 1}: <A line 1, col 1 to line 1, col 2 of module M>\n/\\ x = ${k}\n`).join('\n'));
  for (let i = 0; i < iterations; i++) {
    const kind = r(10);
    const input = kind < 7 ? mutate(r, files) : kind < 9 ? JSON.stringify(randomJson(r)) : mutate(r, [{ text: JSON.stringify(randomJson(r)) }]);
    let out;
    try { out = checkOne(input); } catch (e) {
      const err = new Error(`iteration ${i} (seed ${seed}): ${e.message}\n--- input (first 2,000 characters) ---\n${input.slice(0, 2000)}`);
      throw err;
    }
    if (out.ok) ok++; else failed++;
    if ((i + 1) % 1000 === 0) log(`${i + 1} inputs: ${ok} parsed, ${failed} refused with a message`);
  }
  return { iterations, ok, failed, corpus: files.length };
}

if (import.meta.url === `file://${process.argv[1]}`) {
  const a = process.argv.slice(2);
  const opt = (n, d) => { const k = a.indexOf(`--${n}`); return k >= 0 ? Number(a[k + 1]) : d; };
  try {
    const res = fuzz({ iterations: opt('iterations', 5000), seed: opt('seed', 1), log: (m) => console.log(m) });
    console.log(`fuzz-trace: ${res.iterations} inputs from ${res.corpus} corpus files: ${res.ok} parsed, ${res.failed} refused with a message, 0 crashes`);
  } catch (e) {
    console.error(`fuzz-trace: FAIL ${e.message}`);
    process.exit(1);
  }
}
