// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Build-time TLA+ (and PlusCal) highlighter. Emits <span class> only, never
// inline styles. Every operator carries its ASCII form, a typeset glyph and its
// spoken reading (AUTHORING.md §9.5):
//   <span class="o"><span class="oa" aria-hidden="true">/\</span>
//     <span class="ot w2" aria-hidden="true">∧</span><span class="vh">and</span></span>
// CSS shows .oa (ASCII, default) or .ot (typeset) depending on html[data-symbols].
// The .ot glyph is padded to the ASCII width so aligned conjunct lists stay aligned.

/** The operator sheet: ASCII, typeset glyph, spoken reading. Also feeds /reference/. */
export const OPERATORS = [
  ['/\\', '∧', 'and'],
  ['\\/', '∨', 'or'],
  ['~', '¬', 'not'],
  ['=>', '⇒', 'implies'],
  ['<=>', '⇔', 'if and only if'],
  ['==', '≜', 'is defined as'],
  ['\\in', '∈', 'in'],
  ['\\notin', '∉', 'not in'],
  ['#', '≠', 'not equal to'],
  ['/=', '≠', 'not equal to'],
  ['<=', '≤', 'less than or equal to'],
  ['=<', '≤', 'less than or equal to'],
  ['>=', '≥', 'greater than or equal to'],
  ['\\A', '∀', 'for all'],
  ['\\E', '∃', 'there exists'],
  ['\\AA', '∀∀', 'for all, temporally'],
  ['\\EE', '∃∃', 'there exists, temporally'],
  ["'", '′', 'prime'],
  ['[]', '□', 'always'],
  ['<>', '◇', 'eventually'],
  ['~>', '⇝', 'leads to'],
  ['-+->', '⇸', 'guarantees while'],
  ['\\cup', '∪', 'union'],
  ['\\union', '∪', 'union'],
  ['\\cap', '∩', 'intersection'],
  ['\\intersect', '∩', 'intersection'],
  ['\\subseteq', '⊆', 'subset of or equal to'],
  ['\\subset', '⊂', 'proper subset of'],
  ['\\supseteq', '⊇', 'superset of or equal to'],
  ['\\', '∖', 'set minus'],
  ['\\X', '×', 'cross'],
  ['\\times', '×', 'cross'],
  ['|->', '↦', 'maps to'],
  ['->', '→', 'to'],
  ['<<', '⟨', 'tuple of'],
  ['>>', '⟩', 'end tuple'],
  ['\\o', '∘', 'concatenated with'],
  ['\\circ', '∘', 'concatenated with'],
  ['\\div', '÷', 'integer divided by'],
  ['\\cdot', '·', 'composed with'],
  ['\\land', '∧', 'and'],
  ['\\lor', '∨', 'or'],
  ['\\lnot', '¬', 'not'],
  ['\\neg', '¬', 'not'],
  ['\\equiv', '≡', 'is equivalent to'],
  ['\\leq', '≤', 'less than or equal to'],
  ['\\geq', '≥', 'greater than or equal to'],
];

const OP_MAP = new Map(OPERATORS.map(([a, t, s]) => [a, { t, s }]));
// Symbolic operators, longest first, for greedy matching.
const SYMBOLIC = OPERATORS.map((o) => o[0]).filter((a) => !/^\\[A-Za-z]/.test(a) && a !== '\\' && a !== "'")
  .sort((a, b) => b.length - a.length);

const KEYWORDS = new Set(('ASSUME ASSUMPTION AXIOM BOOLEAN CASE CHOOSE CONSTANT CONSTANTS DOMAIN ELSE ENABLED EXCEPT ' +
  'EXTENDS IF IN INSTANCE LET LOCAL MODULE OTHER SF_ SUBSET THEN THEOREM LEMMA UNCHANGED UNION VARIABLE VARIABLES ' +
  'WF_ WITH RECURSIVE LAMBDA STRING Nat Int Seq TRUE FALSE').split(' '));
const PCAL = new Set(('algorithm fair process variables variable begin end while do if then else elsif either or ' +
  'with await when skip goto call return procedure macro define assert print').split(' '));

export function escapeHtml(s) {
  return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
}

function opSpan(ascii) {
  const o = OP_MAP.get(ascii);
  if (!o) return `<span class="p">${escapeHtml(ascii)}</span>`;
  const w = Math.min(ascii.length, 9);
  return `<span class="o"><span class="oa" aria-hidden="true">${escapeHtml(ascii)}</span>` +
    `<span class="ot w${w}" aria-hidden="true">${o.t}</span><span class="vh">${escapeHtml(o.s)}</span></span>`;
}

const span = (cls, text) => `<span class="${cls}">${escapeHtml(text)}</span>`;

/**
 * Highlight TLA+ source. Returns HTML (no wrapper element).
 * PlusCal inside "(* --algorithm ... *)" or "(* --fair algorithm ... *)" is
 * highlighted as code rather than as a comment.
 */
export function highlightTla(src) {
  const s = String(src).replace(/\r\n?/g, '\n');
  let out = '';
  let i = 0;
  let pcal = false; // inside a PlusCal algorithm comment
  let lineStart = true;
  while (i < s.length) {
    const c = s[i];
    if (c === '\n') { out += '\n'; i++; lineStart = true; continue; }
    const atLineStart = lineStart;
    if (c !== ' ' && c !== '\t') lineStart = false;
    // Module rules: ---- MODULE X ---- and ====
    if (atLineStart && /^(-{4,}|={4,})/.test(s.slice(i, i + 4))) {
      const end = s.indexOf('\n', i);
      const line = s.slice(i, end < 0 ? s.length : end);
      const m = /^(-{4,}\s*)(MODULE)(\s+)([A-Za-z0-9_]+)(\s*-*)$/.exec(line);
      out += m ? span('r', m[1]) + span('k', m[2]) + m[3] + span('d', m[4]) + span('r', m[5]) : span('r', line);
      i += line.length;
      continue;
    }
    // Comments
    if (s.startsWith('\\*', i)) {
      const end = s.indexOf('\n', i);
      const text = s.slice(i, end < 0 ? s.length : end);
      out += span('c', text);
      i += text.length;
      continue;
    }
    if (s.startsWith('(*', i)) {
      if (!pcal && /^\(\*\s*--(fair\s+)?algorithm\b/.test(s.slice(i, i + 40))) {
        out += span('c', '(*');
        i += 2;
        pcal = true;
        continue;
      }
      let depth = 0, j = i;
      while (j < s.length) {
        if (s.startsWith('(*', j)) { depth++; j += 2; } else if (s.startsWith('*)', j)) { depth--; j += 2; if (!depth) break; } else j++;
      }
      // Keep comment spans per line so line-based CSS never breaks.
      out += s.slice(i, j).split('\n').map((l) => (l ? span('c', l) : '')).join('\n');
      i = j;
      continue;
    }
    if (pcal && s.startsWith('*)', i)) { out += span('c', '*)'); i += 2; pcal = false; continue; }
    if (pcal && s.startsWith('--', i) && /^--(fair\s+)?algorithm/.test(s.slice(i, i + 20))) {
      const m = /^--(fair\s+)?algorithm/.exec(s.slice(i));
      out += span('k', m[0]);
      i += m[0].length;
      continue;
    }
    // Strings
    if (c === '"') {
      let j = i + 1;
      while (j < s.length && s[j] !== '"' && s[j] !== '\n') j += s[j] === '\\' ? 2 : 1;
      out += span('s', s.slice(i, j + 1));
      i = j + 1;
      continue;
    }
    // Numbers
    if (/[0-9]/.test(c) && !/[A-Za-z0-9_]/.test(s[i - 1] || '')) {
      const m = /^[0-9]+/.exec(s.slice(i));
      out += span('n', m[0]);
      i += m[0].length;
      continue;
    }
    // WF_ / SF_
    if ((s.startsWith('WF_', i) || s.startsWith('SF_', i)) && !/[A-Za-z0-9_]/.test(s[i - 1] || '')) {
      out += span('k', s.slice(i, i + 3));
      i += 3;
      continue;
    }
    // Identifiers and keywords
    if (/[A-Za-z_]/.test(c)) {
      const m = /^[A-Za-z_][A-Za-z0-9_]*/.exec(s.slice(i));
      const w = m[0];
      const rest = s.slice(i + w.length, s.indexOf('\n', i) < 0 ? s.length : s.indexOf('\n', i));
      if (KEYWORDS.has(w) || (pcal && PCAL.has(w))) out += span('k', w);
      else if (atLineStart && /^\s*(\([^)]*\)|\[[^\]]*\])?\s*==/.test(rest)) out += span('d', w);
      else out += escapeHtml(w);
      i += w.length;
      continue;
    }
    // Backslash operators: \in, \A, \cup, ... and bare \ (set minus)
    if (c === '\\') {
      const m = /^\\[A-Za-z]+/.exec(s.slice(i));
      if (m && OP_MAP.has(m[0])) { out += opSpan(m[0]); i += m[0].length; continue; }
      if (m) { out += span('p', m[0]); i += m[0].length; continue; }
      if (s[i + 1] === '/') { out += opSpan('\\/'); i += 2; continue; }
      out += opSpan('\\');
      i += 1;
      continue;
    }
    if (c === "'") { out += opSpan("'"); i++; continue; }
    const sym = SYMBOLIC.find((a) => s.startsWith(a, i));
    if (sym) { out += opSpan(sym); i += sym.length; continue; }
    out += escapeHtml(c);
    i++;
  }
  return out;
}
