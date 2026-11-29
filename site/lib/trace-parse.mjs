// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Trace Theater's parser (AUTHORING.md §9.4). Turns whatever a learner drops
// on the lab into one trace model:
//
//   - TLC's console output, plain or -tool mode (pasted or saved to a file);
//   - TLC's -dumpTrace json file;
//   - the engine's generated/traces/<key>.json (schema v1);
//   - a Tier A lab data file (labs/data/<lab>/<key>.json).
//
// It runs in a Web Worker in the browser (assets/labs/trace-worker.js) and in
// Node for the tests and the fuzzer. It never throws: every input gives
// { ok: true, ... } or { ok: false, error }. It never evaluates anything, and
// its output is plain data (strings, numbers, booleans, arrays, objects) that
// the page renders with textContent only.
//
// Trace model:
//   { ok: true, format, verdict: { kind, name } | null, vars: [name, ...],
//     steps: [{ n, action, vals: [value per var, or null when absent] }],
//     loop: null | { to: n, action } | { stutter: true }, notes: [text] }
// Values use the §7.11 JSON encoding; text that does not parse is { raw }.

import { parseValue, formatValue } from './tla-value.mjs';

export const MAX_BYTES = 5 * 1024 * 1024;
export const MAX_STEPS = 10000;
export const MAX_VARS = 500;
const MAX_RAW = 2000;     // characters kept of a value that does not parse
const MAX_DEPTH = 200;

const fail = (error) => ({ ok: false, error });
const isObj = (x) => x !== null && typeof x === 'object' && !Array.isArray(x);
const own = (o, k) => Object.prototype.hasOwnProperty.call(o, k);
const defProp = (o, k, v) => Object.defineProperty(o, k, { value: v, enumerable: true, writable: true, configurable: true });
const NAME = /^[A-Za-z_][A-Za-z0-9_]*$/;

/** Parse anything Trace Theater accepts. `input` is a string. */
export function parseTrace(input) {
  try {
    if (typeof input !== 'string') return fail('Nothing to read: the input is not text.');
    if (input.length > MAX_BYTES) return fail(`The input is larger than ${MAX_BYTES / 1024 / 1024} MB. Trim it to the part that holds the trace.`);
    const text = input.replace(/^﻿/, '');
    if (!text.trim()) return fail('The input is empty.');
    if (/^\s*[{[]/.test(text)) {
      let j;
      try { j = JSON.parse(text); } catch { return fail('This looks like JSON, but it does not parse as JSON.'); }
      return fromJson(j);
    }
    return fromText(text);
  } catch (e) {
    // Defensive: the parser is written not to throw, but a bug must not take the page down.
    return fail(`The trace could not be read (${String(e && e.message ? e.message : e).slice(0, 160)}).`);
  }
}

/* ------------------------------------------------------------------ */
/* Values                                                              */
/* ------------------------------------------------------------------ */

const raw = (s) => ({ raw: String(s).slice(0, MAX_RAW) });

/** Value text as TLC prints it -> encoded value, or { raw } if it does not parse. */
function valueFromText(s) {
  const t = s.trim();
  try { return parseValue(t); } catch { return raw(t); }
}

/** A -dumpTrace json value (lossy) -> encoded value. */
function fromTlcJson(x, d = 0) {
  if (d > MAX_DEPTH) return raw('…');
  if (typeof x === 'number' || typeof x === 'boolean' || typeof x === 'string') return x;
  if (Array.isArray(x)) return { seq: x.map((y) => fromTlcJson(y, d + 1)) };
  if (isObj(x)) {
    const rec = {};
    for (const k of Object.keys(x)) defProp(rec, k, fromTlcJson(x[k], d + 1));
    return { rec };
  }
  return raw(String(x));
}

/** Check that untrusted JSON really is an encoded value; repair what is not. */
function cleanEncoded(x, d = 0) {
  if (d > MAX_DEPTH) return raw('…');
  if (typeof x === 'number') return Number.isFinite(x) ? x : raw(String(x));
  if (typeof x === 'boolean' || typeof x === 'string') return x;
  if (!isObj(x)) return raw(JSON.stringify(x) ?? String(x));
  const keys = Object.keys(x);
  if (keys.length === 1) {
    const k = keys[0], v = x[k];
    if (k === 'mv' && typeof v === 'string') return { mv: v };
    if (k === 'raw') return raw(typeof v === 'string' ? v : JSON.stringify(v));
    if ((k === 'set' || k === 'seq') && Array.isArray(v)) return { [k]: v.map((y) => cleanEncoded(y, d + 1)) };
    if (k === 'rec' && isObj(v)) { const rec = {}; for (const f of Object.keys(v)) defProp(rec, f, cleanEncoded(v[f], d + 1)); return { rec }; }
    if (k === 'fn' && Array.isArray(v) && v.every((p) => Array.isArray(p) && p.length === 2)) return { fn: v.map(([a, b]) => [cleanEncoded(a, d + 1), cleanEncoded(b, d + 1)]) };
  }
  let s;
  try { s = JSON.stringify(x); } catch { s = '?'; }
  return raw(s);
}

/** Display text for an encoded value; never throws. */
export function show(v) {
  if (v === null || v === undefined) return '(absent)';
  try { return formatValue(v); } catch { return raw(JSON.stringify(v)).raw; }
}

/* ------------------------------------------------------------------ */
/* Building the model                                                  */
/* ------------------------------------------------------------------ */

class Builder {
  constructor(format) {
    this.format = format;
    this.vars = [];
    this.index = new Map();
    this.steps = [];
    this.notes = [];
    this.verdict = null;
    this.loop = null;
    this.truncated = false;
  }
  varIndex(name) {
    if (this.index.has(name)) return this.index.get(name);
    if (this.vars.length >= MAX_VARS) return -1;
    this.index.set(name, this.vars.length);
    this.vars.push(name);
    return this.vars.length - 1;
  }
  /** pairs: [[name, value], ...] */
  add(n, action, pairs) {
    if (this.steps.length >= MAX_STEPS) { this.truncated = true; return false; }
    const vals = [];
    let dropped = false;
    for (const [name, v] of pairs) {
      const k = this.varIndex(String(name));
      if (k < 0) { dropped = true; continue; }
      vals[k] = v;
    }
    if (dropped && !this.droppedVars) { this.droppedVars = true; this.notes.push(`Only the first ${MAX_VARS} variables are shown.`); }
    this.steps.push({ n, action: String(action ?? '').slice(0, 300), vals });
    return true;
  }
  done() {
    if (!this.steps.length) return fail('No trace found. Trace Theater reads TLC\'s console output (from "State 1:" on), a -dumpTrace json file, or a trace file from this course.');
    const w = this.vars.length;
    for (const s of this.steps) { for (let k = 0; k < w; k++) if (s.vals[k] === undefined) s.vals[k] = null; s.vals.length = w; }
    if (this.truncated) this.notes.push(`The trace is longer than ${MAX_STEPS} states; only the first ${MAX_STEPS} are shown.`);
    if (this.loop && this.loop.to !== undefined && !this.steps.some((s) => s.n === this.loop.to)) {
      this.notes.push(`The trace loops back to state ${this.loop.to}, which is not in the part shown.`);
    }
    return { ok: true, format: this.format, verdict: this.verdict, vars: this.vars, steps: this.steps, loop: this.loop, notes: this.notes };
  }
}

/* ------------------------------------------------------------------ */
/* TLC console text                                                    */
/* ------------------------------------------------------------------ */

const HEADER = /^(?:State )?(\d{1,9}): (.*)$/;
// Starts with a literal, so a long line cannot make it backtrack quadratically.
const LOCATION = / line \d{1,9}, col \d{1,9} to line \d{1,9}, col \d{1,9} of module [^\s>]{1,200}\s*$/;

function actionName(inner) {
  const s = inner.slice(0, 600).replace(LOCATION, '').trim();
  return s === 'Initial predicate' ? 'Initial predicate' : s;
}

function verdictFromText(text) {
  let m;
  if ((m = /Invariant (\S+) is violated/.exec(text))) return { kind: 'invariant', name: m[1].replace(/\.$/, '') };
  if ((m = /Temporal propert(?:y|ies) (\S+) (?:was|is|were) violated/.exec(text))) return { kind: 'property', name: m[1] === 'were' ? '' : m[1].replace(/\.$/, '') };
  if (/Temporal properties were violated/.test(text)) return { kind: 'property', name: '' };
  if ((m = /Action property (\S{1,200})[^\n]{0,200} is violated/.exec(text))) return { kind: 'action-property', name: m[1] };
  if (/Deadlock reached/.test(text)) return { kind: 'deadlock', name: '' };
  if (/Assert(?:ion)? (?:evaluated to FALSE|failed)|first argument of Assert/.test(text)) return { kind: 'assert', name: '' };
  return null;
}

/** Split a state body into "name = value" parts (continuation lines joined). */
function bodyPairs(lines) {
  const parts = [];
  for (const line of lines) {
    if (/^\s*\/\\\s/.test(line)) parts.push(line.replace(/^\s*\/\\\s+/, ''));
    else if (parts.length && /^\s/.test(line)) parts[parts.length - 1] += ' ' + line.trim();
    else parts.push(line.trim());
  }
  const pairs = [];
  for (const p of parts) {
    const m = /^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*([\s\S]*)$/.exec(p);
    if (m) pairs.push([m[1], valueFromText(m[2])]);
  }
  return pairs;
}

function fromText(text) {
  const tool = /@!@!@STARTMSG/.test(text);
  const lines = text.replace(/\r\n?/g, '\n').split('\n').filter((l) => !/^@!@!@(START|END)MSG\b/.test(l));
  const b = new Builder(tool ? 'tlc-tool' : 'tlc-text');
  b.verdict = verdictFromText(text);
  let k = 0;
  // Find the first state header of a trace: number 1.
  while (k < lines.length) {
    const m = HEADER.exec(lines[k]);
    if (m && m[1] === '1' && /^<.*>$|^Stuttering$/.test(m[2].trim())) break;
    k++;
  }
  if (k >= lines.length) return b.done();
  let expect = 1;
  while (k < lines.length) {
    const plainBack = /^Back to state (\d{1,9})(?::\s*<(.*)>)?\s*$/.exec(lines[k]);
    if (plainBack) { b.loop = { to: Number(plainBack[1]), action: plainBack[2] ? actionName(plainBack[2]) : '' }; break; }
    const m = HEADER.exec(lines[k]);
    if (!m) break;
    const rest = m[2].trim();
    // A lasso closes with "State 7: Back to state 5: <A>" (plain) or
    // "5: Back to state: <A>" (-tool mode, which numbers it by its target).
    const bm = /^Back to state(?: (\d{1,9}))?:?\s*(?:<(.*)>)?$/.exec(rest);
    if (bm) { b.loop = { to: Number(bm[1] || m[1]), action: bm[2] ? actionName(bm[2]) : '' }; break; }
    if (Number(m[1]) !== expect) break;
    k++;
    if (rest === 'Stuttering') { b.loop = { stutter: true }; break; }
    const am = /^<(.*)>$/.exec(rest);
    if (!am) break;
    const body = [];
    while (k < lines.length && lines[k].trim() !== '' && !HEADER.test(lines[k])) body.push(lines[k++]);
    if (!b.add(Number(m[1]), actionName(am[1]), bodyPairs(body))) break;
    while (k < lines.length && lines[k].trim() === '') k++;
    expect++;
  }
  return b.done();
}

/* ------------------------------------------------------------------ */
/* JSON inputs                                                         */
/* ------------------------------------------------------------------ */

function fromJson(j) {
  if (isObj(j) && isObj(j.counterexample)) return fromDumpTrace(j);
  if (isObj(j) && j.v === 1 && Array.isArray(j.states)) return fromEngine(j);
  if (isObj(j) && Array.isArray(j.states) && Array.isArray(j.trace)) return fromLab(j);
  if (isObj(j) && Array.isArray(j.states) && Array.isArray(j.edges)) return fail('This lab data file has no trace: TLC found no violation in that model.');
  return fail('This JSON is not a trace Trace Theater knows: expected a -dumpTrace json file, a course trace file, or lab data.');
}

function actionLabel(a) {
  if (!isObj(a)) return '';
  const name = typeof a.name === 'string' ? a.name : '';
  const params = Array.isArray(a.parameters) ? a.parameters.filter((p) => typeof p === 'string') : [];
  if (!params.length || !isObj(a.context)) return name;
  return `${name}(${params.map((p) => (own(a.context, p) ? show(fromTlcJson(a.context[p])) : '?')).join(', ')})`;
}

function fromDumpTrace(j) {
  const b = new Builder('tlc-json');
  const cx = j.counterexample;
  const states = Array.isArray(cx.state) ? cx.state : [];
  const actions = Array.isArray(cx.action) ? cx.action : [];
  const order = Array.isArray(j.vars) ? j.vars.filter((v) => typeof v === 'string') : [];
  order.forEach((v) => b.varIndex(v));
  for (let k = 0; k < states.length; k++) {
    const entry = states[k];
    if (!Array.isArray(entry) || !isObj(entry[1])) continue;
    const n = Number.isInteger(entry[0]) ? entry[0] : k + 1;
    const act = k === 0 ? 'Initial predicate' : actionLabel(Array.isArray(actions[k - 1]) ? actions[k - 1][1] : null);
    if (!b.add(n, act, Object.keys(entry[1]).map((v) => [v, fromTlcJson(entry[1][v])]))) break;
  }
  // A last action that goes back (or stays) closes a lasso.
  const last = actions[actions.length - 1];
  if (Array.isArray(last) && Array.isArray(last[0]) && Array.isArray(last[2]) && actions.length >= states.length && states.length) {
    const from = last[0][0], to = last[2][0];
    if (Number.isInteger(from) && Number.isInteger(to) && to <= from) {
      const sameState = JSON.stringify(last[0][1]) === JSON.stringify(last[2][1]);
      b.loop = to === from && sameState ? { stutter: true } : { to, action: actionLabel(last[1]) };
    }
  }
  b.notes.push('Read from TLC\'s JSON dump, which is lossy: sets print as sequences, and model values as strings.');
  return b.done();
}

function fromEngine(j) {
  const b = new Builder('engine-json');
  if (Array.isArray(j.vars)) j.vars.filter((v) => typeof v === 'string').forEach((v) => b.varIndex(v));
  if (isObj(j.verdict) && typeof j.verdict.kind === 'string') b.verdict = { kind: j.verdict.kind === 'violation' ? 'invariant' : j.verdict.kind.slice(0, 40), name: typeof j.verdict.name === 'string' ? j.verdict.name : '' };
  j.states.forEach((st, k) => {
    if (!isObj(st)) return;
    const v = isObj(st.v) ? st.v : {};
    const text = isObj(st.text) ? st.text : {};
    const names = [...new Set([...Object.keys(v), ...Object.keys(text)])];
    const pairs = names.map((name) => [name, own(v, name) ? cleanEncoded(v[name]) : valueFromText(String(text[name]))]);
    const act = k === 0 ? 'Initial predicate' : actionName(String(st.action ?? ''));
    b.add(Number.isInteger(st.n) ? st.n : k + 1, act, pairs);
  });
  if (j.stutter === true) b.loop = { stutter: true };
  else if (Number.isInteger(j.loopTo)) b.loop = { to: j.loopTo, action: typeof j.loopAction === 'string' ? j.loopAction : '' };
  return b.done();
}

function fromLab(j) {
  const b = new Builder('lab-json');
  const byId = new Map();
  for (const s of j.states) if (isObj(s) && isObj(s.v)) byId.set(s.id, s.v);
  if (Array.isArray(j.vars)) j.vars.filter((v) => typeof v === 'string').forEach((v) => b.varIndex(v));
  const edges = Array.isArray(j.edges) ? j.edges.filter(isObj) : [];
  const act = (a, c) => edges.find((e) => e.from === a && e.to === c)?.action;
  for (let k = 0; k < j.trace.length; k++) {
    const v = byId.get(j.trace[k]);
    if (!v) return fail(`The lab file's trace names state ${String(j.trace[k]).slice(0, 20)}, which it does not contain.`);
    const label = k === 0 ? 'Initial predicate' : act(j.trace[k - 1], j.trace[k]);
    if (!b.add(k + 1, typeof label === 'string' ? label : '', Object.keys(v).map((name) => [name, cleanEncoded(v[name])]))) break;
  }
  if (isObj(j.verdict) && typeof j.verdict.kind === 'string' && j.verdict.holds === false) b.verdict = { kind: j.verdict.kind, name: typeof j.verdict.name === 'string' ? j.verdict.name : '' };
  if (j.loopTo !== undefined && j.loopTo !== null) {
    const last = j.trace[j.trace.length - 1];
    const pos = j.trace.indexOf(j.loopTo);
    if (last === j.loopTo) b.loop = { stutter: true };
    else if (pos >= 0) b.loop = { to: pos + 1, action: act(last, j.loopTo) || '' };
  }
  return b.done();
}

/* ------------------------------------------------------------------ */
/* Helpers the page uses                                               */
/* ------------------------------------------------------------------ */

/** Indices of the variables whose value changed from step k-1 to step k. */
export function changedAt(model, k) {
  if (k === 0) return model.vars.map((_, i) => i);
  const a = model.steps[k - 1].vals, b = model.steps[k].vals;
  const out = [];
  for (let i = 0; i < model.vars.length; i++) if (show(a[i]) !== show(b[i])) out.push(i);
  return out;
}

export function verdictText(v) {
  if (!v) return '';
  const name = v.name && NAME.test(v.name) ? v.name : '';
  switch (v.kind) {
    case 'invariant': return `invariant ${name} violated`.replace('  ', ' ');
    case 'property': return `property ${name} violated`.replace('  ', ' ');
    case 'action-property': return `action property ${name} violated`.replace('  ', ' ');
    case 'deadlock': return 'deadlock reached';
    case 'assert': return 'assertion failed';
    default: return String(v.kind).slice(0, 40);
  }
}
