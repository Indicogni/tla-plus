// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// State Graph Explorer, Tier B core (AUTHORING.md §7.11). Pure functions, no DOM,
// shared by the page module, its Web Worker, the Node tests and labgen's TLC
// cross-check, so that the graph a learner sees is computed by the code CI tests.
//
//   parseExpr(text)          the builder's closed grammar -> syntax tree (no eval)
//   evaluate(tree, state)    TLC's meaning for that grammar, with an error where TLC errors
//   compileModel(model)      a state-graph-model/1 table -> checked actions, or field errors
//   explore(compiled, opts)  BFS over the reachable states, capped -> Tier A shaped data
//   sameGraph, levels, layout  re-exported from state-graph-layout.js
//   toTla(model)             the table written out as a TLA+ module (not checked here)

export const STATE_CAP = 50000;
export const EDGE_CAP = 500000;
const INT_MAX = 2147483647; // TLC's integers are 32-bit
const INT_MIN = -2147483648;
const RANGE_CAP = 10000;

export class ExprError extends Error {
  constructor(msg, pos) { super(msg); this.pos = pos; }
}

export const GRAMMAR = 'integers, TRUE and FALSE, "strings", variable names, + - * \\div %, = # < <= > >=, /\\ \\/ ~, IF THEN ELSE and parentheses';

/* ------------------------------------------------------------------ */
/* Tokens                                                              */
/* ------------------------------------------------------------------ */

// Longest spelling first. ASCII TLA+ plus the typeset glyphs people paste.
const SPELL = [
  ['\\land', '/\\'], ['\\lor', '\\/'], ['\\lnot', '~'], ['\\neg', '~'], ['\\div', '\\div'],
  ['/\\', '/\\'], ['\\/', '\\/'], ['/=', '#'], ['<=', '<='], ['=<', '<='], ['>=', '>='],
  ['∧', '/\\'], ['∨', '\\/'], ['¬', '~'], ['≠', '#'], ['≤', '<='], ['≥', '>='],
  ['=', '='], ['#', '#'], ['<', '<'], ['>', '>'], ['+', '+'], ['-', '-'], ['*', '*'], ['%', '%'],
  ['~', '~'], ['(', '('], [')', ')'], ['{', '{'], ['}', '}'], [',', ','],
];
// Things people will try that the grammar leaves out, with the reason.
const OUTSIDE = [
  ['<=>', 'equivalence (<=>)'], ['=>', 'implication (=>); write ~A \\/ B'], ['\\in', '\\in; it belongs only in the update column, as "becomes one of"'],
  ['\\notin', '\\notin'], ['\\A', 'quantifiers (\\A)'], ['\\E', 'quantifiers (\\E)'], ['..', 'ranges (..)'], ['\\cup', 'set operators'],
  ['\\cap', 'set operators'], ['\\subseteq', 'set operators'], ['[', 'functions and records ([ ])'], [']', 'functions and records ([ ])'],
  ['<<', 'tuples (<< >>)'], ['/', 'division with /; write \\div'], ['^', 'powers (^)'],
];
const KW = new Set(['IF', 'THEN', 'ELSE', 'TRUE', 'FALSE']);
const RESERVED = new Set(['ASSUME', 'ASSUMPTION', 'AXIOM', 'BOOLEAN', 'CASE', 'CHOOSE', 'CONSTANT', 'CONSTANTS', 'DOMAIN', 'ELSE', 'ENABLED',
  'EXCEPT', 'EXTENDS', 'FALSE', 'IF', 'IN', 'INSTANCE', 'LET', 'LOCAL', 'MODULE', 'OTHER', 'STRING', 'SUBSET', 'THEN', 'THEOREM', 'TRUE',
  'UNCHANGED', 'UNION', 'VARIABLE', 'VARIABLES', 'WITH', 'LAMBDA', 'RECURSIVE', 'Init', 'Next', 'Spec', 'vars', 'TypeOK']);

export function tokenize(src) {
  const out = [];
  const s = String(src ?? '');
  let i = 0;
  while (i < s.length) {
    const c = s[i];
    if (/\s/.test(c)) { i++; continue; }
    if (c === '\'') throw new ExprError('Primes belong in the "what changes" column. A condition, and the right side of an update, read the current state.', i);
    if (/[0-9]/.test(c)) {
      let j = i;
      while (j < s.length && /[0-9]/.test(s[j])) j++;
      if (/[A-Za-z_.]/.test(s[j] || '') && s.slice(j, j + 2) !== '..') throw new ExprError(`"${s.slice(i, j + 1)}" is not a number.`, i);
      const v = Number(s.slice(i, j));
      if (v > INT_MAX) throw new ExprError(`${s.slice(i, j)} is larger than TLC's largest integer, ${INT_MAX}.`, i);
      out.push({ t: 'num', v, p: i, e: j });
      i = j;
      continue;
    }
    if (c === '"') {
      let j = i + 1, v = '';
      for (;;) {
        if (j >= s.length) throw new ExprError('This string has no closing quote.', i);
        const d = s[j];
        if (d === '"') break;
        if (d === '\\') {
          const n = s[j + 1];
          if (n === '"' || n === '\\') v += n;
          else if (n === 'n') v += '\n';
          else if (n === 't') v += '\t';
          else throw new ExprError(`Unknown escape \\${n || ''} in a string.`, j);
          j += 2;
          continue;
        }
        v += d;
        j++;
      }
      out.push({ t: 'str', v, p: i, e: j + 1 });
      i = j + 1;
      continue;
    }
    if (/[A-Za-z_]/.test(c)) {
      let j = i;
      while (j < s.length && /[A-Za-z0-9_]/.test(s[j])) j++;
      const w = s.slice(i, j);
      out.push({ t: KW.has(w) ? 'kw' : 'id', v: w, p: i, e: j });
      i = j;
      continue;
    }
    const bad = OUTSIDE.find(([sp]) => s.startsWith(sp, i) && !(sp === '/' && (s.startsWith('/\\', i) || s.startsWith('/=', i))));
    const ok = SPELL.find(([sp]) => s.startsWith(sp, i));
    if (bad && (!ok || bad[0].length > ok[0].length)) throw new ExprError(`The builder's grammar leaves out ${bad[1]}. It has ${GRAMMAR}.`, i);
    if (ok) {
      if (ok[1] === '\\div' && /[A-Za-z0-9_]/.test(s[i + ok[0].length] || '')) throw new ExprError(`Unknown operator "${s.slice(i).match(/^\\[A-Za-z]+/)[0]}".`, i);
      out.push({ t: 'op', v: ok[1], p: i, e: i + ok[0].length });
      i += ok[0].length;
      continue;
    }
    if (c === '\\') throw new ExprError(`Unknown operator "${(s.slice(i).match(/^\\[A-Za-z]*/) || ['\\'])[0]}". The builder has ${GRAMMAR}.`, i);
    throw new ExprError(`Unexpected character "${c}".`, i);
  }
  out.push({ t: 'end', p: s.length, e: s.length });
  return out;
}

/* ------------------------------------------------------------------ */
/* Parser: TLA+ precedence ranges, parentheses where TLA+ needs them   */
/* ------------------------------------------------------------------ */

// [low, high, associative]. Two operators whose ranges overlap cannot be mixed
// without parentheses (SANY rejects a + b % c), unless they are the same
// associative operator (a + b + c).
const INFIX = {
  '/\\': [3, 3, true], '\\/': [3, 3, true],
  '=': [5, 5, false], '#': [5, 5, false], '<': [5, 5, false], '<=': [5, 5, false], '>': [5, 5, false], '>=': [5, 5, false],
  '+': [10, 10, true], '-': [11, 11, true], '%': [10, 11, false], '*': [13, 13, true], '\\div': [13, 13, false],
};
const PREFIX = { '~': [4, 4], '-': [12, 12] };

export function parseExpr(src) {
  const toks = tokenize(src);
  const r = new Parser(toks);
  if (r.peek().t === 'end') throw new ExprError('This is empty. Write an expression, for example TRUE.', 0);
  const tree = r.expr();
  const t = r.peek();
  if (t.t !== 'end') throw new ExprError(`Unexpected ${show(t.v)} after a complete expression.`, t.p);
  return tree;
}

/** A comma list, with or without braces: {e1, e2} or e1, e2. Returns trees and source slices. */
export function parseList(src) {
  const s = String(src ?? '');
  const toks = tokenize(s);
  const r = new Parser(toks);
  const braced = r.peek().t === 'op' && r.peek().v === '{';
  if (braced) r.next();
  const trees = [], srcs = [];
  const closeOk = () => braced && r.peek().t === 'op' && r.peek().v === '}';
  if (!closeOk() && r.peek().t !== 'end') {
    for (;;) {
      const start = r.peek().p;
      trees.push(r.expr());
      srcs.push(s.slice(start, r.toks[r.i - 1].e).trim());
      if (r.peek().t === 'op' && r.peek().v === ',') { r.next(); continue; }
      break;
    }
  }
  if (braced) {
    if (!closeOk()) throw new ExprError('This set has no closing brace.', r.peek().p);
    r.next();
  }
  if (r.peek().t !== 'end') throw new ExprError(`Unexpected ${show(r.peek().v)}. Separate the values with commas.`, r.peek().p);
  return { trees, srcs };
}

class Parser {
  constructor(toks) { this.toks = toks; this.i = 0; }
  peek() { return this.toks[this.i]; }
  next() { return this.toks[this.i++]; }
  isOp(v) { const t = this.peek(); return t.t === 'op' && t.v === v; }
  isKw(v) { const t = this.peek(); return t.t === 'kw' && t.v === v; }

  expr() {
    const out = [], ops = [];
    // A leading /\ or \/ is a one-line bullet: TLA+ allows it.
    if (this.isOp('/\\') || this.isOp('\\/')) this.next();
    const reduce = () => {
      const o = ops.pop();
      if (o.pre) { const a = out.pop(); out.push({ k: 'un', op: o.v, a, p: o.p }); return; }
      const b = out.pop(), a = out.pop();
      out.push({ k: 'bin', op: o.v, a, b, p: o.p });
    };
    for (;;) {
      const t = this.peek();
      if (t.t === 'op' && PREFIX[t.v]) {
        this.next();
        const [lo, hi] = PREFIX[t.v];
        // A prefix operator as the right operand of a tighter infix one (1 * -2, 1 = ~a) needs parentheses in TLA+.
        const top = ops[ops.length - 1];
        if (top && !top.pre && lo <= top.hi) throw new ExprError(`Add parentheses: TLA+ does not accept ${t.v === '-' ? 'a minus sign' : '~'} straight after ${top.v}.`, t.p);
        ops.push({ v: t.v, pre: true, lo, hi, p: t.p });
        continue;
      }
      out.push(this.primary());
      const o = this.peek();
      if (!(o.t === 'op' && INFIX[o.v])) break;
      this.next();
      const [lo, hi, assoc] = INFIX[o.v];
      const cur = { v: o.v, lo, hi, assoc, p: o.p };
      while (ops.length) {
        const top = ops[ops.length - 1];
        if (top.hi < cur.lo) break;
        if (cur.hi < top.lo) { reduce(); continue; }
        if (!top.pre && top.v === cur.v && cur.assoc) { reduce(); continue; }
        throw new ExprError(`Add parentheses: TLA+ does not decide how ${top.v === cur.v ? `a chain of ${cur.v}` : `${top.v} and ${cur.v}`} group${top.v === cur.v ? 's' : ''}.`, cur.p);
      }
      ops.push(cur);
    }
    while (ops.length) reduce();
    return out[0];
  }

  primary() {
    const t = this.next();
    if (t.t === 'num') return { k: 'lit', v: t.v };
    if (t.t === 'str') return { k: 'lit', v: t.v };
    if (t.t === 'kw' && (t.v === 'TRUE' || t.v === 'FALSE')) return { k: 'lit', v: t.v === 'TRUE' };
    if (t.t === 'id') return { k: 'var', name: t.v, p: t.p };
    if (t.t === 'op' && t.v === '(') {
      if (this.isOp(')')) throw new ExprError('Empty parentheses.', t.p);
      const e = this.expr();
      if (!this.isOp(')')) throw new ExprError('This parenthesis is never closed.', t.p);
      this.next();
      return e;
    }
    if (t.t === 'kw' && t.v === 'IF') {
      const c = this.expr();
      if (!this.isKw('THEN')) throw new ExprError('IF needs a THEN.', this.peek().p);
      this.next();
      const a = this.expr();
      if (!this.isKw('ELSE')) throw new ExprError('IF … THEN needs an ELSE: TLA+ has no IF without one.', this.peek().p);
      this.next();
      const b = this.expr(); // ELSE reaches as far right as it can, as in TLA+
      return { k: 'if', c, a, b, p: t.p };
    }
    if (t.t === 'end') throw new ExprError('The expression stops too early: a value is missing at the end.', t.p);
    throw new ExprError(`Expected a value, found ${show(t.v)}.`, t.p);
  }
}

/* ------------------------------------------------------------------ */
/* Evaluation, with TLC's errors                                       */
/* ------------------------------------------------------------------ */

export function show(v) {
  if (typeof v === 'string') return JSON.stringify(v);
  if (typeof v === 'boolean') return v ? 'TRUE' : 'FALSE';
  return String(v);
}
const kind = (v) => (typeof v === 'number' ? 'an integer' : typeof v === 'string' ? 'a string' : 'TRUE or FALSE');
const int = (v, op) => { if (typeof v !== 'number') throw new ExprError(`${op} needs integers, and ${show(v)} is ${kind(v)}. TLC stops with an error here.`); return v; };
const bool = (v, op) => { if (typeof v !== 'boolean') throw new ExprError(`${op} needs TRUE or FALSE, and ${show(v)} is ${kind(v)}. TLC stops with an error here.`); return v; };
const fit = (n) => { if (n > INT_MAX || n < INT_MIN) throw new ExprError(`${n} is outside TLC's integers (${INT_MIN} to ${INT_MAX}).`); return n; };

/** Evaluate a tree against a state (an object of variable values). */
export function evaluate(n, st) {
  switch (n.k) {
    case 'lit': return n.v;
    case 'var': {
      if (!Object.prototype.hasOwnProperty.call(st, n.name)) throw new ExprError(`Unknown name ${n.name}.`, n.p);
      return st[n.name];
    }
    case 'un': {
      const a = evaluate(n.a, st);
      return n.op === '~' ? !bool(a, '~') : fit(-int(a, 'Minus'));
    }
    case 'if': return bool(evaluate(n.c, st), 'IF') ? evaluate(n.a, st) : evaluate(n.b, st);
    case 'bin': {
      const op = n.op;
      // TLC evaluates /\ and \/ left to right and stops early.
      if (op === '/\\') return bool(evaluate(n.a, st), '/\\') ? bool(evaluate(n.b, st), '/\\') : false;
      if (op === '\\/') return bool(evaluate(n.a, st), '\\/') ? true : bool(evaluate(n.b, st), '\\/');
      const a = evaluate(n.a, st), b = evaluate(n.b, st);
      switch (op) {
        case '=': case '#': {
          if (typeof a !== typeof b) throw new ExprError(`TLC cannot compare ${show(a)} with ${show(b)}: one is ${kind(a)}, the other ${kind(b)}. It stops with an error.`, n.p);
          return op === '=' ? a === b : a !== b;
        }
        case '<': return int(a, '<') < int(b, '<');
        case '<=': return int(a, '<=') <= int(b, '<=');
        case '>': return int(a, '>') > int(b, '>');
        case '>=': return int(a, '>=') >= int(b, '>=');
        case '+': return fit(int(a, '+') + int(b, '+'));
        case '-': return fit(int(a, '-') - int(b, '-'));
        case '*': return fit(int(a, '*') * int(b, '*'));
        case '\\div': {
          if (int(b, '\\div') === 0) throw new ExprError(`${show(a)} \\div 0: TLC stops with a division-by-zero error.`, n.p);
          return fit(Math.floor(int(a, '\\div') / b));
        }
        case '%': {
          if (int(b, '%') <= 0) throw new ExprError(`${show(a)} % ${b}: TLC requires the right side of % to be positive.`, n.p);
          const x = int(a, '%');
          return ((x % b) + b) % b;
        }
        default: throw new ExprError(`Unknown operator ${op}.`, n.p);
      }
    }
    default: throw new ExprError('Unknown expression.');
  }
}

/** Every variable name a tree reads. */
export function namesIn(n, out = new Set()) {
  if (!n) return out;
  if (n.k === 'var') out.add(n.name);
  for (const c of [n.a, n.b, n.c]) if (c) namesIn(c, out);
  return out;
}

/* ------------------------------------------------------------------ */
/* Domains and models (schema state-graph-model/1)                     */
/* ------------------------------------------------------------------ */

/** {range:[lo,hi]} | {values:[...]} | {bool:true}  ->  list of values. */
export function domainValues(d) {
  if (!d || typeof d !== 'object') throw new ExprError('A variable needs a set of values.');
  if (d.bool) return [false, true];
  if (Array.isArray(d.range)) {
    const [lo, hi] = d.range;
    if (!Number.isInteger(lo) || !Number.isInteger(hi)) throw new ExprError('A range needs two integers, as in 0..2.');
    if (lo > hi) throw new ExprError(`${lo}..${hi} is empty: the first number must not be larger than the second.`);
    if (hi - lo + 1 > RANGE_CAP) throw new ExprError(`${lo}..${hi} has more than ${RANGE_CAP} values. Keep the builder's models small.`);
    return Array.from({ length: hi - lo + 1 }, (_, k) => lo + k);
  }
  if (Array.isArray(d.values)) {
    if (!d.values.length) throw new ExprError('The set of values is empty. A variable needs at least one value.');
    const seen = new Set();
    for (const v of d.values) {
      if (typeof v !== 'string') throw new ExprError('A set of values holds strings, as in {"closed", "open"}.');
      if (seen.has(v)) throw new ExprError(`${show(v)} is listed twice.`);
      seen.add(v);
    }
    return d.values.slice();
  }
  throw new ExprError('A variable\'s values are a range (0..2), a set of strings ({"on", "off"}) or BOOLEAN.');
}

export function domainText(d) {
  if (!d) return '';
  if (d.bool) return 'BOOLEAN';
  if (Array.isArray(d.range)) return `${d.range[0]}..${d.range[1]}`;
  if (Array.isArray(d.values)) return `{${d.values.map(show).join(', ')}}`;
  return '';
}

/** "0..2", "{\"a\", \"b\"}", "BOOLEAN"  ->  a domain object, or an ExprError. */
export function parseDomain(text) {
  const s = String(text ?? '').trim();
  if (s === 'BOOLEAN') return { bool: true };
  const m = /^(-?\d+)\s*\.\.\s*(-?\d+)$/.exec(s);
  if (m) { const d = { range: [Number(m[1]), Number(m[2])] }; domainValues(d); return d; }
  if (s.startsWith('{')) {
    const { trees } = parseList(s);
    const values = trees.map((t) => {
      if (t.k !== 'lit' || typeof t.v !== 'string') throw new ExprError('A set of values lists strings, as in {"closed", "open"}. For numbers write a range, as in 0..2.');
      return t.v;
    });
    const d = { values };
    domainValues(d);
    return d;
  }
  throw new ExprError('Write a range (0..2), a set of strings ({"on", "off"}) or BOOLEAN.');
}

const IDENT = /^[A-Za-z_][A-Za-z0-9_]*$/;
function checkName(name, what) {
  if (typeof name !== 'string' || !name.trim()) return `Give the ${what} a name.`;
  if (!IDENT.test(name)) return `"${name}" is not a TLA+ name: use letters, digits and _, starting with a letter.`;
  if (!/[A-Za-z]/.test(name)) return `"${name}" needs at least one letter.`;
  if (RESERVED.has(name)) return `"${name}" is a TLA+ keyword or a name the TLA+ view uses. Pick another.`;
  return null;
}

/**
 * Check and compile a model. Errors carry a path the editor attaches to its
 * field: "vars.1.name", "vars.1.domain", "vars.1.init", "actions.0.name",
 * "actions.0.guard", "actions.0.updates.a".
 */
export function compileModel(model) {
  const errors = [];
  const err = (path, msg) => errors.push({ path, msg });
  const vars = [];
  const names = new Set();
  (model?.vars || []).forEach((v, k) => {
    const ne = checkName(v.name, 'variable');
    if (ne) err(`vars.${k}.name`, ne);
    else if (names.has(v.name)) err(`vars.${k}.name`, `Two variables are called ${v.name}.`);
    names.add(v.name);
    let values = null;
    try { values = domainValues(v.domain); } catch (e) { err(`vars.${k}.domain`, e.message); }
    if (values && !values.some((x) => x === v.init)) err(`vars.${k}.init`, `The start value ${show(v.init)} is not one of ${v.name}'s values.`);
    vars.push({ name: v.name, values, init: v.init, domain: v.domain });
  });
  if (!vars.length) err('vars', 'A model needs at least one variable.');
  const actions = [];
  const anames = new Set();
  const blanks = [];
  const known = new Set(vars.map((v) => v.name));
  const unknown = (tree, path) => {
    for (const n of namesIn(tree)) if (!known.has(n)) { err(path, `Unknown name ${n}. The variables are ${[...known].join(', ') || 'none yet'}.`); return true; }
    return false;
  };
  (model?.actions || []).forEach((a, k) => {
    const ne = checkName(a.name, 'action');
    if (ne) err(`actions.${k}.name`, ne);
    else if (anames.has(a.name)) err(`actions.${k}.name`, `Two actions are called ${a.name}.`);
    else if (known.has(a.name)) err(`actions.${k}.name`, `${a.name} is already a variable's name.`);
    anames.add(a.name);
    let guard = null;
    try { guard = parseExpr(a.guard ?? ''); unknown(guard, `actions.${k}.guard`); } catch (e) { err(`actions.${k}.guard`, e.message); }
    const updates = vars.map((v) => {
      const u = a.updates ? a.updates[v.name] : undefined;
      const path = `actions.${k}.updates.${v.name}`;
      if (u === undefined || u === null || u === '' || u === 'any') { blanks.push({ action: a.name, var: v.name }); return { kind: 'any' }; }
      if (u === 'unchanged') return { kind: 'same' };
      try {
        if (typeof u.eq === 'string') { const t = parseExpr(u.eq); unknown(t, path); return { kind: 'eq', trees: [t] }; }
        if (Array.isArray(u.in)) {
          const trees = u.in.map((x) => parseExpr(x));
          trees.forEach((t) => unknown(t, path));
          return { kind: 'in', trees };
        }
      } catch (e) { err(path, e.message); return { kind: 'same' }; }
      err(path, 'An update is "unchanged", "becomes" an expression, or "becomes one of" a set.');
      return { kind: 'same' };
    });
    actions.push({ name: a.name, guard, updates });
  });
  return { ok: errors.length === 0, errors, vars, actions, blanks };
}

/* ------------------------------------------------------------------ */
/* Breadth-first search                                                */
/* ------------------------------------------------------------------ */

const keyOf = (vals) => JSON.stringify(vals);

/**
 * Explore every reachable state. The result has the Tier A shape
 * ({vars, init, states:[{id, v}], edges:[{from, to, action}]}) plus:
 *   truncated: false | 'states' | 'edges'
 *   error:     null | {msg, state, action, path}   (TLC would stop here too)
 *   outside:   [{id, var, value}]  states with a value outside its variable's domain
 *              (not explored further; a TypeOK invariant would catch them in TLC)
 */
export function explore(c, { cap = STATE_CAP, edgeCap = EDGE_CAP } = {}) {
  const names = c.vars.map((v) => v.name);
  const domains = c.vars.map((v) => v.values);
  const inDomain = c.vars.map((v) => new Set(v.values.map(keyOf)));
  const states = [], edges = [], outside = [];
  const ids = new Map();
  const res = { vars: names, init: [], states, edges, truncated: false, error: null, outside };
  const toObj = (vals) => Object.fromEntries(names.map((n, k) => [n, vals[k]]));
  const add = (vals) => {
    const key = keyOf(vals);
    if (ids.has(key)) return { id: ids.get(key), fresh: false };
    const id = states.length + 1;
    ids.set(key, id);
    states.push({ id, v: toObj(vals) });
    const bad = vals.findIndex((x, k) => !inDomain[k].has(keyOf(x)));
    if (bad >= 0) outside.push({ id, var: names[bad], value: vals[bad] });
    return { id, fresh: bad < 0 };
  };
  const start = add(c.vars.map((v) => v.init));
  res.init.push(start.id);
  const queue = [c.vars.map((v) => v.init)];
  const qid = [start.id];
  const seenEdge = new Set();
  for (let head = 0; head < queue.length; head++) {
    const vals = queue[head], from = qid[head];
    const st = toObj(vals);
    for (const a of c.actions) {
      let path = null;
      try {
        path = 'guard';
        if (!bool(evaluate(a.guard, st), 'A condition')) continue;
        const choices = a.updates.map((u, k) => {
          path = `updates.${names[k]}`;
          if (u.kind === 'same') return [vals[k]];
          if (u.kind === 'any') return domains[k];
          const out = [], seen = new Set();
          for (const t of u.trees) { const x = evaluate(t, st); const kx = keyOf(x); if (!seen.has(kx)) { seen.add(kx); out.push(x); } }
          return out;
        });
        // Every combination of the choices is one successor.
        const pick = new Array(choices.length).fill(0);
        if (choices.some((ch) => !ch.length)) continue; // x' \in {} is FALSE: the action is disabled
        for (;;) {
          const next = pick.map((p, k) => choices[k][p]);
          const r = add(next);
          if (states.length > cap) { states.pop(); ids.delete(keyOf(next)); if (outside.length && outside[outside.length - 1].id > cap) outside.pop(); res.truncated = 'states'; return res; }
          const ek = `${from}>${r.id}>${a.name}`;
          if (!seenEdge.has(ek)) {
            seenEdge.add(ek);
            edges.push({ from, to: r.id, action: a.name });
            if (edges.length >= edgeCap) { res.truncated = 'edges'; return res; }
          }
          if (r.fresh) { queue.push(next); qid.push(r.id); }
          let k = pick.length - 1;
          while (k >= 0 && ++pick[k] === choices[k].length) { pick[k] = 0; k--; }
          if (k < 0) break;
        }
      } catch (e) {
        res.error = { msg: e.message, state: from, action: a.name, path };
        return res;
      }
    }
  }
  return res;
}

/** Run a whole model: compile, then explore. */
export function run(model, opts) {
  const c = compileModel(model);
  if (!c.ok) return { compiled: c, data: null };
  return { compiled: c, data: explore(c, opts) };
}

export { levels, layout, sameGraph } from './state-graph-layout.js';

/* ------------------------------------------------------------------ */
/* The table as TLA+ (shown to the learner, never claimed as checked)  */
/* ------------------------------------------------------------------ */

export function toTla(model) {
  const vars = model.vars || [];
  const names = vars.map((v) => v.name);
  const mod = IDENT.test(model.id || '') ? model.id : 'BuilderModel';
  const L = [];
  const wrap = (e) => (/\\\/|\/\\|∧|∨|\\land|\\lor/.test(e) ? `(${e.trim()})` : e.trim());
  L.push(`---- MODULE ${mod} ----`, 'EXTENDS Integers', '', `VARIABLES ${names.join(', ')}`, `vars == << ${names.join(', ')} >>`, '');
  L.push('TypeOK ==', ...vars.map((v) => `    /\\ ${v.name} \\in ${domainText(v.domain)}`), '');
  L.push('Init ==', ...vars.map((v) => `    /\\ ${v.name} = ${show(v.init)}`), '');
  for (const a of model.actions || []) {
    L.push(`${a.name} ==`);
    const g = String(a.guard ?? '').trim();
    if (g && g !== 'TRUE') L.push(`    /\\ ${wrap(g)}`);
    const same = [];
    for (const n of names) {
      const u = a.updates ? a.updates[n] : undefined;
      if (u === 'unchanged') same.push(n);
      else if (u && typeof u.eq === 'string') L.push(`    /\\ ${n}' = ${wrap(u.eq)}`);
      else if (u && Array.isArray(u.in)) L.push(`    /\\ ${n}' \\in {${u.in.map((x) => x.trim()).join(', ')}}`);
      else L.push(`    \\* ${n}' is not mentioned, so it may be anything: TLC refuses to run this (see 02-02).`);
    }
    if (same.length) L.push(`    /\\ UNCHANGED ${same.length === 1 ? same[0] : `<< ${same.join(', ')} >>`}`);
    if (!(g && g !== 'TRUE') && !names.some((n) => a.updates && a.updates[n] && a.updates[n] !== 'unchanged') && !same.length) L.push('    /\\ TRUE');
    L.push('');
  }
  const acts = (model.actions || []).map((a) => a.name);
  L.push('Next ==', ...(acts.length ? acts.map((n) => `    \\/ ${n}`) : ['    FALSE']), '', 'Spec == Init /\\ [][Next]_vars', '====');
  return L.join('\n') + '\n';
}
