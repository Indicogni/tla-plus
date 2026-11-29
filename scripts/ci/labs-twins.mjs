#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Tier B twin cross-check (AUTHORING §7.11, §10 labs.yml; DECISIONS chapter 01, open question 2).
// Every builder model labs/models/state-graph/<Id>.json names its TLA+ twin (a fact key). This
// script explores the model with its own breadth-first search over the §7.11 guarded-command
// grammar, dumps the twin's state graph with TLC (`-dump dot,actionlabels`, the §8.3 flags), and
// requires the two reachable sets to be equal. Edge sets (per action, self-loops included) are
// compared too and reported as warnings, because §7.11 binds only the reachable sets.
//
//   node scripts/ci/labs-twins.mjs [--model TinyLock]
//
// The evaluator here is independent of the lab's in-browser one on purpose: two implementations
// agreeing with TLC is the evidence. Needs TLA_JAVA and the pinned jar.

import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { cpSync, mkdtempSync, readFileSync, readdirSync, rmSync, existsSync } from 'node:fs';
import { join, dirname, basename } from 'node:path';
import { tmpdir } from 'node:os';
import { ROOT, Findings, args } from './lib.mjs';

const { convert } = await import(join(ROOT, 'site/lib/labgen.mjs'));
const a = args();
const f = new Findings('labs-twins');
const java = process.env.TLA_JAVA || 'java';
const jar = process.env.TLA_JAR || join(ROOT, '.tools/tla2tools.jar');
const MAX_STATES = 50000; // the builder's cap (§7.11)

/* ---------------- the §7.11 expression grammar ---------------- */

function tokenize(src) {
  const toks = [];
  const rx = /\s*(?:(\d+)|("(?:[^"\\]|\\.)*")|(\/\\|\\\/|\\div|<=|>=|\/=|=<|[-+*%=#<>~()])|([A-Za-z_][A-Za-z0-9_]*))/y;
  let m;
  rx.lastIndex = 0;
  while (rx.lastIndex < src.length) {
    if (/^\s*$/.test(src.slice(rx.lastIndex))) break;
    const at = rx.lastIndex;
    m = rx.exec(src);
    if (!m) throw new Error(`cannot read "${src.slice(at, at + 12)}"`);
    if (m[1] !== undefined) toks.push({ t: 'num', v: Number(m[1]) });
    else if (m[2] !== undefined) toks.push({ t: 'str', v: JSON.parse(m[2]) });
    else if (m[3] !== undefined) toks.push({ t: 'op', v: m[3] === '=<' ? '<=' : m[3] });
    else toks.push({ t: 'id', v: m[4] });
  }
  return toks;
}

/** Parse to a closure env => value. Precedence: IF < \/ < /\ < ~ < comparison < + - < * \div % < unary -. */
export function compile(src) {
  const toks = tokenize(src);
  let i = 0;
  const peek = () => toks[i];
  const eat = (v) => { const t = toks[i]; if (!t || t.v !== v) throw new Error(`expected ${v} in: ${src}`); i++; return t; };
  const isOp = (v) => peek() && peek().t !== 'str' && peek().v === v;
  function expr() {
    if (peek()?.t === 'id' && peek().v === 'IF') {
      i++; const c = expr(); eat('THEN'); const x = expr(); eat('ELSE'); const y = expr();
      return (e) => (bool(c(e)) ? x(e) : y(e));
    }
    return or();
  }
  function or() { let l = and(); while (isOp('\\/')) { i++; const r = and(), L = l; l = (e) => bool(L(e)) || bool(r(e)); } return l; }
  function and() { let l = not(); while (isOp('/\\')) { i++; const r = not(), L = l; l = (e) => bool(L(e)) && bool(r(e)); } return l; }
  function not() { if (isOp('~')) { i++; const x = not(); return (e) => !bool(x(e)); } return cmp(); }
  function cmp() {
    const l = add();
    const ops = { '=': (x, y) => x === y, '#': (x, y) => x !== y, '/=': (x, y) => x !== y, '<': (x, y) => num(x) < num(y), '<=': (x, y) => num(x) <= num(y), '>': (x, y) => num(x) > num(y), '>=': (x, y) => num(x) >= num(y) };
    if (peek() && peek().t === 'op' && ops[peek().v]) { const op = ops[toks[i++].v]; const r = add(); return (e) => op(l(e), r(e)); }
    return l;
  }
  function add() { let l = mul(); while (isOp('+') || isOp('-')) { const o = toks[i++].v, r = mul(), L = l; l = o === '+' ? (e) => num(L(e)) + num(r(e)) : (e) => num(L(e)) - num(r(e)); } return l; }
  function mul() {
    let l = unary();
    while (isOp('*') || isOp('\\div') || isOp('%')) {
      const o = toks[i++].v, r = unary(), L = l;
      // TLA+ \div and % floor toward negative infinity.
      if (o === '*') l = (e) => num(L(e)) * num(r(e));
      else if (o === '\\div') l = (e) => Math.floor(num(L(e)) / nz(num(r(e))));
      else l = (e) => { const d = nz(num(r(e))); return ((num(L(e)) % d) + d) % d; };
    }
    return l;
  }
  function unary() { if (isOp('-')) { i++; const x = unary(); return (e) => -num(x(e)); } return atom(); }
  function atom() {
    const t = toks[i++];
    if (!t) throw new Error(`unexpected end of: ${src}`);
    if (t.t === 'num' || t.t === 'str') return () => t.v;
    if (t.t === 'op' && t.v === '(') { const x = expr(); eat(')'); return x; }
    if (t.t === 'id') {
      if (t.v === 'TRUE') return () => true;
      if (t.v === 'FALSE') return () => false;
      return (e) => { if (!(t.v in e)) throw new Error(`unknown variable ${t.v}`); return e[t.v]; };
    }
    throw new Error(`unexpected "${t.v}" in: ${src}`);
  }
  const fn = expr();
  if (i !== toks.length) throw new Error(`unexpected "${toks[i].v}" in: ${src}`);
  return fn;
}
const bool = (x) => { if (typeof x !== 'boolean') throw new Error(`expected a boolean, got ${JSON.stringify(x)}`); return x; };
const num = (x) => { if (!Number.isInteger(x)) throw new Error(`expected an integer, got ${JSON.stringify(x)}`); return x; };
const nz = (x) => { if (x === 0) throw new Error('division by zero'); return x; };

function domainValues(d) {
  if (d.range) { const out = []; for (let k = d.range[0]; k <= d.range[1]; k++) out.push(k); return out; }
  if (d.values) return d.values;
  if (d.bool) return [false, true];
  throw new Error(`unknown domain ${JSON.stringify(d)}`);
}

const key = (vars, st) => JSON.stringify(vars.map((v) => st[v]));

function explore(model) {
  const vars = model.vars.map((v) => v.name);
  const domains = Object.fromEntries(model.vars.map((v) => [v.name, domainValues(v.domain)]));
  const acts = model.actions.map((x) => ({
    name: x.name,
    guard: compile(x.guard || 'TRUE'),
    upd: vars.map((v) => {
      const u = x.updates?.[v];
      if (u === undefined || u === null || u === '') return { kind: 'fan' };
      if (u === 'unchanged') return { kind: 'same' };
      if (u.eq !== undefined) return { kind: 'eq', fn: compile(String(u.eq)) };
      if (u.in !== undefined) return { kind: 'in', fns: u.in.map((s) => compile(String(s))) };
      throw new Error(`action ${x.name}: cannot read the update for ${v}`);
    }),
  }));
  const init = Object.fromEntries(model.vars.map((v) => [v.name, v.init]));
  const seen = new Map([[key(vars, init), init]]);
  const edges = new Set();
  const queue = [init];
  while (queue.length) {
    const s = queue.shift();
    for (const act of acts) {
      if (!bool(act.guard(s))) continue;
      let partial = [{}];
      act.upd.forEach((u, k) => {
        const v = vars[k];
        const choices = u.kind === 'same' ? [s[v]] : u.kind === 'eq' ? [u.fn(s)] : u.kind === 'in' ? u.fns.map((g) => g(s)) : domains[v];
        partial = partial.flatMap((p) => choices.map((c) => ({ ...p, [v]: c })));
      });
      for (const t of partial) {
        for (const v of vars) if (!domains[v].includes(t[v])) throw new Error(`action ${act.name} sets ${v} to ${JSON.stringify(t[v])}, outside its domain`);
        const kt = key(vars, t);
        edges.add(`${key(vars, s)}|${kt}|${act.name}`);
        if (!seen.has(kt)) {
          if (seen.size >= MAX_STATES) throw new Error(`more than ${MAX_STATES} states`);
          seen.set(kt, t);
          queue.push(t);
        }
      }
    }
  }
  return { vars, states: new Set(seen.keys()), edges };
}

/* ---------------- TLC side ---------------- */

function tlcGraph(twinKey) {
  const cfg = join(ROOT, 'chapters', `${twinKey}.cfg`);
  if (!existsSync(cfg)) throw new Error(`twin cfg chapters/${twinKey}.cfg does not exist`);
  const work = mkdtempSync(join(tmpdir(), 'twin-'));
  try {
    for (const n of readdirSync(dirname(cfg))) if (/\.(tla|cfg)$/.test(n)) cpSync(join(dirname(cfg), n), join(work, n));
    const cfgName = basename(cfg);
    const module = cfgName.split('.')[0];
    const cmd = ['-XX:+UseParallelGC', '-cp', jar, 'tlc2.TLC', '-workers', '1', '-fp', '7', '-seed', '1', '-noGenerateSpecTE',
      '-metadir', join(work, 'states'), '-dump', 'dot,actionlabels', join(work, 'graph.dot'), '-config', cfgName, module];
    try { execFileSync(java, cmd, { cwd: work, stdio: 'pipe', timeout: 120000 }); } catch (e) {
      // A violation or deadlock still writes the reachable graph TLC explored; only a missing dump is fatal.
      if (!existsSync(join(work, 'graph.dot'))) throw new Error(`TLC did not dump a graph: ${String(e.stdout || e.message).split('\n').filter((l) => /Error|error/.test(l)).slice(0, 2).join(' / ')}`);
    }
    return convert({ lab: 'state-graph', key: twinKey, variant: 'base', jar: 'x', dot: readFileSync(join(work, 'graph.dot'), 'utf8') });
  } finally {
    rmSync(work, { recursive: true, force: true });
  }
}

function plain(v) {
  if (v && typeof v === 'object' && 'mv' in v) return v.mv;
  return v;
}

/* ---------------- main ---------------- */

const lock = readFileSync(join(ROOT, 'tools.lock'), 'utf8');
const want = /^tla2tools\.sha256\s*=\s*(\S+)/m.exec(lock)?.[1];
if (!existsSync(jar) || createHash('sha256').update(readFileSync(jar)).digest('hex') !== want) {
  console.error('labs-twins: the jar is missing or does not match tools.lock; run scripts/get-tools.sh');
  process.exit(2);
}
const dir = join(ROOT, 'labs/models/state-graph');
const only = a.opt('model');
const models = existsSync(dir) ? readdirSync(dir).filter((n) => n.endsWith('.json') && (!only || n === `${only}.json`)).sort() : [];
if (!models.length) f.warn('labs/models/state-graph', 0, 'no builder models found');
for (const n of models) {
  const rel = `labs/models/state-graph/${n}`;
  let model, mine, tlc;
  try { model = JSON.parse(readFileSync(join(dir, n), 'utf8')); } catch (e) { f.error(rel, 1, `not valid JSON: ${e.message}`); continue; }
  if (model.schema !== 'state-graph-model/1') f.warn(rel, 0, `schema is ${model.schema}, expected state-graph-model/1`);
  if (!model.twin) { f.error(rel, 0, 'no twin: every course builder model names its TLA+ twin (§7.11)'); continue; }
  try { mine = explore(model); } catch (e) { f.error(rel, 0, `builder BFS failed: ${e.message}`); continue; }
  try { tlc = tlcGraph(model.twin); } catch (e) { f.error(rel, 0, `twin ${model.twin}: ${e.message}`); continue; }
  const tvars = [...tlc.vars].sort(), mvars = [...mine.vars].sort();
  if (JSON.stringify(tvars) !== JSON.stringify(mvars)) { f.error(rel, 0, `variables differ: model [${mvars}] vs twin [${tvars}]`); continue; }
  const idKey = new Map(tlc.states.map((s) => [s.id, key(mine.vars, Object.fromEntries(Object.entries(s.v).map(([k, v]) => [k, plain(v)])))]));
  const tset = new Set(idKey.values());
  const onlyMine = [...mine.states].filter((k) => !tset.has(k));
  const onlyTlc = [...tset].filter((k) => !mine.states.has(k));
  if (onlyMine.length || onlyTlc.length) {
    f.error(rel, 0, `reachable sets differ from ${model.twin}: ${onlyMine.length} states only in the builder model (e.g. ${onlyMine[0] || '-'}), ${onlyTlc.length} only in TLC (e.g. ${onlyTlc[0] || '-'})`);
    continue;
  }
  const tedges = new Set(tlc.edges.map((e) => `${idKey.get(e.from)}|${idKey.get(e.to)}|${String(e.action).replace(/\(.*$/, '').trim()}`));
  const em = [...mine.edges].filter((e) => !tedges.has(e)).length, et = [...tedges].filter((e) => !mine.edges.has(e)).length;
  if (em || et) f.warn(rel, 0, `edges differ from ${model.twin}: ${em} only in the builder model, ${et} only in TLC (reachable sets agree)`);
  console.log(`ok    ${rel}  ${mine.states.size} states, equal to ${model.twin}`);
}
process.exit(f.finish());
