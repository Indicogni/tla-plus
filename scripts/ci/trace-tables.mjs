#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Hand-typed trace tables in checkpoint tasks must match the trace TLC printed (BUILDER-NOTES
// rule 1: no claim rests on a run done by hand). A checkpoint trace task shows a counterexample
// as a Markdown table without action names, so `./tla gen` cannot render it; this lint compares
// every cell with generated/traces/, which `./tla facts` writes from the pinned jar and
// `./tla facts --check` keeps fresh.
//
//   node scripts/ci/trace-tables.mjs [--root <course root>]
//
// For every checkpoints/*/traces/*/TASK.md with a table whose first header cell is "State":
//   - the folder's trace is the one JSON file under generated/traces/<the same folder>/;
//   - each column is a variable (`x`) or one entry of a function or record variable (`pc[b1]`,
//     `pc["nightly"]`); a column that names no variable (a value the task derives from the
//     others, such as a refinement's shadow) is listed as not checked;
//   - the columns cover every variable of the trace, and every key of a variable shown by entry;
//   - the numbered rows are states 1..N of the trace, all of them, in order, and every cell equals
//     the state's value (whitespace and one pair of enclosing parentheses aside);
//   - a "back to K" row matches the trace's loop back to state K, and a trace with a loop or a
//     final stutter must show it.
// No table found at all is an error too: a check that checks nothing is not evidence.

import { readFileSync, readdirSync, existsSync, statSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { ROOT as LINT_ROOT, Findings, args } from './lib.mjs';

const a = args();
const ROOT = a.opt('root') ? resolve(a.opt('root')) : LINT_ROOT;
const f = new Findings('trace-tables');

const dirs = (p) => (existsSync(p) ? readdirSync(p).filter((n) => statSync(join(p, n)).isDirectory()).sort() : []);

/** TLA+ text of a value in the engine's JSON encoding (generated/traces/*.json, "v"). */
function render(v) {
  if (typeof v === 'number') return String(v);
  if (typeof v === 'boolean') return v ? 'TRUE' : 'FALSE';
  if (typeof v === 'string') return JSON.stringify(v);
  if (v && typeof v === 'object') {
    if ('mv' in v) return v.mv;
    if ('raw' in v) return v.raw;
    if ('set' in v) return `{${v.set.map(render).join(', ')}}`;
    if ('seq' in v) return `<<${v.seq.map(render).join(', ')}>>`;
    if ('rec' in v) return `[${Object.entries(v.rec).map(([k, x]) => `${k} |-> ${render(x)}`).join(', ')}]`;
    if ('fn' in v) return `(${v.fn.map(([k, x]) => `${render(k)} :> ${render(x)}`).join(' @@ ')})`;
  }
  return JSON.stringify(v);
}

/** Whitespace-insensitive form outside strings, without one pair of parentheses around the whole. */
function canon(s) {
  let out = '';
  for (let i = 0; i < s.length; ) {
    if (s[i] === '"') {
      let j = i + 1;
      while (j < s.length && s[j] !== '"') j += s[j] === '\\' ? 2 : 1;
      out += s.slice(i, j + 1);
      i = j + 1;
    } else if (/\s/.test(s[i])) {
      const prev = out.slice(-1), next = s.slice(i).trimStart()[0] || '';
      if (/\w/.test(prev) && /\w/.test(next)) out += ' ';
      while (i < s.length && /\s/.test(s[i])) i++;
    } else out += s[i++];
  }
  if (out.startsWith('(') && out.endsWith(')')) {
    let depth = 0, whole = true;
    for (let i = 0; i < out.length; i++) {
      if (out[i] === '(') depth++;
      else if (out[i] === ')' && --depth === 0 && i < out.length - 1) { whole = false; break; }
    }
    if (whole) out = out.slice(1, -1);
  }
  return out;
}

/** Cells of a table row: `| a | b \| c |` -> ["a", "b | c"], backticks removed. */
function cells(line) {
  const parts = [];
  let cur = '';
  const body = line.trim().replace(/^\|/, '').replace(/\|$/, '');
  for (let i = 0; i < body.length; i++) {
    if (body[i] === '\\' && body[i + 1] === '|') { cur += '|'; i++; } else if (body[i] === '|') { parts.push(cur); cur = ''; } else cur += body[i];
  }
  parts.push(cur);
  return parts.map((c) => c.trim().replace(/^`(.*)`$/, '$1').trim());
}

/** The entry of a function or record value at a key written as in TLA+ (b1, "nightly", 2). */
function entry(v, key) {
  const str = /^"(.*)"$/.exec(key);
  const want = str ? str[1] : key;
  if (v && v.rec) return Object.prototype.hasOwnProperty.call(v.rec, want) ? { ok: true, v: v.rec[want] } : { ok: false };
  if (v && v.fn) {
    for (const [k, x] of v.fn) {
      if (str && k === want) return { ok: true, v: x };
      if (!str && ((k && k.mv === want) || (typeof k === 'number' && String(k) === want))) return { ok: true, v: x };
    }
  }
  return { ok: false };
}
const keysOf = (v) => (v && v.rec ? Object.keys(v.rec).map((k) => `"${k}"`) : v && v.fn ? v.fn.map(([k]) => (k && k.mv) || (typeof k === 'string' ? `"${k}"` : String(k))) : null);
const sameKey = (a, b) => a === b || a.replace(/^"(.*)"$/, '$1') === b.replace(/^"(.*)"$/, '$1');

let tables = 0, rowsChecked = 0, cellsChecked = 0;
const notChecked = [];
for (const cp of dirs(join(ROOT, 'checkpoints'))) {
  for (const t of dirs(join(ROOT, 'checkpoints', cp, 'traces'))) {
    const rel = `checkpoints/${cp}/traces/${t}`;
    const task = join(ROOT, rel, 'TASK.md');
    if (!existsSync(task)) continue;
    const lines = readFileSync(task, 'utf8').replace(/\r\n?/g, '\n').split('\n');
    const at = lines.findIndex((l) => /^\|\s*State\s*\|/.test(l));
    if (at < 0) continue;
    const where = `${rel}/TASK.md`;
    tables++;
    const gdir = join(ROOT, 'generated', 'traces', rel);
    const jsons = existsSync(gdir) ? readdirSync(gdir).filter((n) => n.endsWith('.json')).sort() : [];
    if (jsons.length !== 1) {
      f.error(where, at + 1, jsons.length ? `several traces in generated/traces/${rel}/ (${jsons.join(', ')}); cannot tell which one the table shows`
        : `no trace in generated/traces/${rel}/: run ./tla facts, or the cfg no longer fails`);
      continue;
    }
    const tr = JSON.parse(readFileSync(join(gdir, jsons[0]), 'utf8'));
    const src = `generated/traces/${rel}/${jsons[0]}`;
    const header = cells(lines[at]).slice(1);
    const cols = header.map((h) => {
      const m = /^([A-Za-z_][A-Za-z0-9_]*)(?:\[(.+)\])?$/.exec(h);
      if (!m) return { h, bad: true };
      return { h, name: m[1], key: m[2] ?? null, isVar: tr.vars.includes(m[1]) };
    });
    for (const c of cols) {
      if (c.bad) f.error(where, at + 1, `column "${c.h}" is neither a variable nor an entry of one (write x or x[k])`);
      else if (!c.isVar) notChecked.push(`${where}: column ${c.h} (not a variable of ${src})`);
    }
    // Every variable is shown, and a variable shown by entries is shown at every key.
    const first = tr.states[0];
    for (const v of tr.vars) {
      const mine = cols.filter((c) => c.name === v);
      if (!mine.length) { f.error(where, at + 1, `the table leaves out variable ${v} of ${src}`); continue; }
      if (mine.some((c) => c.key === null)) continue;
      const keys = keysOf(first.v[v]);
      if (!keys) { f.error(where, at + 1, `column ${mine[0].h}: ${v} is not a function or record in ${src}`); continue; }
      const missing = keys.filter((k) => !mine.some((c) => sameKey(c.key, k)));
      if (missing.length) f.error(where, at + 1, `the table shows ${v} only at ${mine.map((c) => c.key).join(', ')}; ${src} also has ${missing.join(', ')}`);
    }
    // Rows.
    let n = 0, loopRow = null, stutterRow = false;
    for (let i = at + 2; i < lines.length && /^\|/.test(lines[i]); i++) {
      const row = cells(lines[i]);
      const lab = row[0];
      const back = /^back to (\d+)$/i.exec(lab);
      if (back) { loopRow = Number(back[1]); continue; }
      if (/stutter/i.test(lab)) { stutterRow = true; continue; }
      if (!/^\d+$/.test(lab)) { f.error(where, i + 1, `row label "${lab}" is not a state number, "back to K" or a stutter`); continue; }
      n++;
      if (Number(lab) !== n) { f.error(where, i + 1, `row ${lab} where state ${n} was expected`); continue; }
      const st = tr.states[n - 1];
      if (!st) { f.error(where, i + 1, `state ${n}: ${src} has only ${tr.states.length} states`); continue; }
      rowsChecked++;
      if (row.length - 1 !== cols.length) f.error(where, i + 1, `state ${n} has ${row.length - 1} cells for ${cols.length} columns`);
      cols.forEach((c, k) => {
        if (c.bad || !c.isVar) return;
        const cell = row[k + 1] ?? '';
        let want;
        if (c.key === null) want = st.text?.[c.name] ?? render(st.v[c.name]);
        else {
          const e = entry(st.v[c.name], c.key);
          if (!e.ok) { f.error(where, i + 1, `state ${n}, column ${c.h}: ${c.name} has no entry ${c.key} in ${src}`); return; }
          want = render(e.v);
        }
        cellsChecked++;
        if (canon(cell) !== canon(want)) f.error(where, i + 1, `state ${n}, column ${c.h}: the table says ${cell || '(empty)'}, ${src} says ${want}`);
      });
    }
    if (n !== tr.states.length) f.error(where, at + 1, `the table shows ${n} states; ${src} has ${tr.states.length}`);
    const loopTo = tr.loopTo ?? null;
    if (loopRow !== loopTo) f.error(where, at + 1, loopTo === null ? `a "back to ${loopRow}" row, but ${src} has no loop` : `${src} loops back to state ${loopTo}; the table ${loopRow === null ? 'shows no "back to" row' : `says back to ${loopRow}`}`);
    if (!!tr.stutter !== stutterRow) f.error(where, at + 1, tr.stutter ? `${src} ends in stuttering; the table does not show it` : `a stutter row, but ${src} does not end in stuttering`);
  }
}
if (!tables) f.error('checkpoints', 0, 'no trace table found (a "| State |" table in checkpoints/*/traces/*/TASK.md): nothing was checked');
for (const s of notChecked) console.log(`not checked  ${s}`);
console.log(`trace-tables: ${tables} tables, ${rowsChecked} rows, ${cellsChecked} cells compared with generated/traces/`);
process.exit(f.finish());
