// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// The one parser for TLA+ value text as TLC prints it (dot labels, error
// traces, pasted output). Shared by the site build (Node) and the browser
// (copied to assets/labs/tla-value.js). No dependencies, no eval.
//
// JSON encoding (AUTHORING.md §7.11):
//   int, string, bool -> as is
//   model value       -> { mv: "p1" }
//   set               -> { set: [...] }
//   tuple / sequence  -> { seq: [...] }
//   record            -> { rec: { ... } }
//   function          -> { fn: [[k, v], ...] }

const IDENT = /[A-Za-z_][A-Za-z0-9_]*/y;
// Limits that keep hostile or pasted input from exhausting memory or the stack.
export const MAX_DEPTH = 200;        // nesting of << >>, { }, [ ], ( )
export const MAX_INTERVAL = 10000;   // elements an a..b interval may expand to
const INT = /-?\d+/y;
const WS = /\s*/y;

export class ValueSyntaxError extends Error {
  constructor(msg, text, pos) {
    super(`${msg} at offset ${pos}: ${JSON.stringify(text.slice(Math.max(0, pos - 12), pos + 12))}`);
    this.name = 'ValueSyntaxError';
    this.pos = pos;
  }
}

class Reader {
  constructor(text) { this.t = text; this.i = 0; this.depth = 0; }
  enter() { if (++this.depth > MAX_DEPTH) this.fail(`nesting deeper than ${MAX_DEPTH}`); }
  leave() { this.depth--; }
  ws() { WS.lastIndex = this.i; WS.exec(this.t); this.i = WS.lastIndex; }
  peek(s) { this.ws(); return this.t.startsWith(s, this.i); }
  eat(s) { if (this.peek(s)) { this.i += s.length; return true; } return false; }
  want(s) { if (!this.eat(s)) this.fail(`expected ${JSON.stringify(s)}`); }
  fail(msg) { throw new ValueSyntaxError(msg, this.t, this.i); }
  re(rx) { this.ws(); rx.lastIndex = this.i; const m = rx.exec(this.t); if (!m) return null; this.i = rx.lastIndex; return m[0]; }
  done() { this.ws(); return this.i >= this.t.length; }
}

function readString(r) {
  r.want('"');
  let out = '';
  while (r.i < r.t.length) {
    const c = r.t[r.i++];
    if (c === '"') return out;
    if (c === '\\') {
      const n = r.t[r.i++];
      out += n === 'n' ? '\n' : n === 't' ? '\t' : n === 'r' ? '\r' : n === 'f' ? '\f' : n;
    } else out += c;
  }
  r.fail('unterminated string');
}

function readList(r, close) {
  const items = [];
  if (r.eat(close)) return items;
  do { items.push(readValue(r)); } while (r.eat(','));
  r.want(close);
  return items;
}

function readValue(r) {
  r.enter();
  const v = readValue1(r);
  r.leave();
  return v;
}

function readValue1(r) {
  r.ws();
  if (r.peek('"')) return readString(r);
  if (r.eat('<<')) return { seq: readList(r, '>>') };
  if (r.eat('{')) return { set: readList(r, '}') };
  if (r.peek('[')) {
    r.want('[');
    const rec = {};
    if (r.eat(']')) return { rec };
    do {
      const k = r.re(IDENT);
      if (k === null) r.fail('expected field name');
      r.want('|->');
      // defineProperty, so a field named __proto__ stays an ordinary field.
      Object.defineProperty(rec, k, { value: readValue(r), enumerable: true, writable: true, configurable: true });
    } while (r.eat(','));
    r.want(']');
    return { rec };
  }
  if (r.peek('(')) {
    r.want('(');
    // A parenthesised function: (k1 :> v1 @@ k2 :> v2), or a grouped value.
    const first = readValue(r);
    if (r.eat(':>')) {
      const fn = [[first, readValue(r)]];
      while (r.eat('@@')) {
        const k = readValue(r);
        r.want(':>');
        fn.push([k, readValue(r)]);
      }
      r.want(')');
      return { fn };
    }
    r.want(')');
    return first;
  }
  const n = r.re(INT);
  if (n !== null) {
    const a = Number(n);
    if (r.eat('..')) {
      const m = r.re(INT);
      if (m === null) r.fail('expected interval end');
      const b = Number(m);
      if (b - a + 1 > MAX_INTERVAL) r.fail(`interval ${a}..${b} has more than ${MAX_INTERVAL} elements`);
      const set = [];
      for (let k = a; k <= b; k++) set.push(k);
      return { set };
    }
    return a;
  }
  const id = r.re(IDENT);
  if (id === null) r.fail('expected a value');
  if (id === 'TRUE') return true;
  if (id === 'FALSE') return false;
  return { mv: id };
}

/** Parse one TLA+ value printed by TLC. Throws ValueSyntaxError. */
export function parseValue(text) {
  const r = new Reader(String(text));
  const v = readValue(r);
  if (!r.done()) r.fail('unexpected trailing text');
  return v;
}

/**
 * Parse a state as TLC prints it: lines of "/\ var = value" (continuation
 * lines are joined), or a single "var = value" for one-variable specs.
 * Returns an object { var: value } in the order printed.
 */
export function parseState(text) {
  const lines = String(text).replace(/\r\n?/g, '\n').split('\n');
  const parts = [];
  for (const raw of lines) {
    const line = raw.trimEnd();
    if (!line.trim()) continue;
    if (/^\s*\/\\\s/.test(line)) parts.push(line.replace(/^\s*\/\\\s+/, ''));
    else if (parts.length) parts[parts.length - 1] += ' ' + line.trim();
    else parts.push(line.trim());
  }
  const state = {};
  for (const p of parts) {
    const m = /^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*([\s\S]*)$/.exec(p);
    if (!m) throw new ValueSyntaxError('expected "name = value"', p, 0);
    Object.defineProperty(state, m[1], { value: parseValue(m[2]), enumerable: true, writable: true, configurable: true });
  }
  return state;
}

/** Undo Graphviz label escaping as TLC writes it (\\ -> \, \" -> ", \n -> newline). */
export function unescapeDot(s) {
  let out = '';
  for (let i = 0; i < s.length; i++) {
    const c = s[i];
    if (c === '\\' && i + 1 < s.length) {
      const n = s[++i];
      out += n === 'n' || n === 'l' || n === 'r' ? '\n' : n;
    } else out += c;
  }
  return out;
}

function fmtString(s) {
  return '"' + s.replace(/\\/g, '\\\\').replace(/"/g, '\\"').replace(/\n/g, '\\n').replace(/\t/g, '\\t') + '"';
}

/** Format an encoded value back to TLA+ ASCII text, the way TLC prints it. */
export function formatValue(v) {
  if (v === true) return 'TRUE';
  if (v === false) return 'FALSE';
  if (typeof v === 'number') return String(v);
  if (typeof v === 'string') return fmtString(v);
  if (v && typeof v === 'object') {
    if ('mv' in v) return v.mv;
    if ('raw' in v) return String(v.raw); // the engine's fallback for text it could not parse
    if ('set' in v) return '{' + v.set.map(formatValue).join(', ') + '}';
    if ('seq' in v) return '<<' + v.seq.map(formatValue).join(', ') + '>>';
    if ('rec' in v) return '[' + Object.entries(v.rec).map(([k, x]) => `${k} |-> ${formatValue(x)}`).join(', ') + ']';
    if ('fn' in v) return '(' + v.fn.map(([k, x]) => `${formatValue(k)} :> ${formatValue(x)}`).join(' @@ ') + ')';
  }
  throw new TypeError('not an encoded TLA+ value: ' + JSON.stringify(v));
}

/** Canonical string for equality tests (sets compared order-insensitively). */
export function canonical(v) {
  if (v && typeof v === 'object') {
    if ('set' in v) return '{' + v.set.map(canonical).sort().join(',') + '}';
    if ('seq' in v) return '<<' + v.seq.map(canonical).join(',') + '>>';
    if ('rec' in v) return '[' + Object.keys(v.rec).sort().map((k) => k + ':' + canonical(v.rec[k])).join(',') + ']';
    if ('fn' in v) return '(' + v.fn.map(([k, x]) => canonical(k) + ':>' + canonical(x)).sort().join('@@') + ')';
    if ('mv' in v) return 'mv:' + v.mv;
  }
  return JSON.stringify(v);
}

/**
 * Project an encoded value onto the lossy shape TLC uses in -dumpTrace json
 * (model values become strings, sets and sequences become arrays, records and
 * functions become objects). Used only to match dumped traces to graph states.
 */
export function toTlcJson(v) {
  if (v && typeof v === 'object') {
    if ('mv' in v) return v.mv;
    if ('set' in v) return v.set.map(toTlcJson);
    if ('seq' in v) return v.seq.map(toTlcJson);
    if ('rec' in v) return Object.fromEntries(Object.entries(v.rec).map(([k, x]) => [k, toTlcJson(x)]));
    if ('fn' in v) return Object.fromEntries(v.fn.map(([k, x]) => [typeof k === 'object' && 'mv' in k ? k.mv : typeof k === 'string' ? k : formatValue(k), toTlcJson(x)]));
  }
  return v;
}

/** Order-insensitive canonical form of a TLC -dumpTrace json value. */
export function canonicalTlcJson(x) {
  if (Array.isArray(x)) return '[' + x.map(canonicalTlcJson).sort().join(',') + ']';
  if (x && typeof x === 'object') return '{' + Object.keys(x).sort().map((k) => JSON.stringify(k) + ':' + canonicalTlcJson(x[k])).join(',') + '}';
  return JSON.stringify(x);
}

/** Best-effort display of a TLC -dumpTrace json value (lossy: strings and model values look alike). */
export function formatTlcJson(x) {
  if (Array.isArray(x)) return '<<' + x.map(formatTlcJson).join(', ') + '>>';
  if (x && typeof x === 'object') return '[' + Object.entries(x).map(([k, v]) => `${k} |-> ${formatTlcJson(v)}`).join(', ') + ']';
  if (x === true) return 'TRUE';
  if (x === false) return 'FALSE';
  if (typeof x === 'string') return fmtString(x);
  return String(x);
}
