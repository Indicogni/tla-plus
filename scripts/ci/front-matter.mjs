#!/usr/bin/env node
// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Front-matter and directive validation (AUTHORING §7.3, §7.4, §7.10).
//
//   node scripts/ci/front-matter.mjs
//
// Front matter, for every Markdown file that opens with `---`:
//   - the restricted subset (site/lib/md.mjs parseFrontMatter: key: value, flow lists, no nesting);
//   - chapter READMEs, lessons and exercise READMEs: the same schema checks the site build runs
//     (site/lib/lint.mjs), applied here to every file even when the site build is not run;
//   - AI item READMEs (§7.10): id matches the folder, kind, verdict, tags from the fixed taxonomy,
//     revealed_by (never `human` in chapters 02-05), provenance matching provenance.json;
//   - provenance.json: class curated|observed, date YYYY-MM, notes; observed adds prompt_file
//     (which must exist) and model_family.
//   - the files that must have front matter have it.
// Directives and substitutions, in course Markdown (chapters, checkpoints, capstones, drills,
// solutions, site/pages), outside code fences and inline code:
//   - `:::name` is a known directive, closes with `:::`, never nests; :::exercises and :::expected
//     have no body; :::math and :::tlc carry src=, and a repository src= path exists;
//   - {{fact <key> <field>}}, {{output <key>}}, {{trace <key>}}, :::expected <key> name keys that
//     exist in generated/; {{lesson NN-LL}} names a lesson that exists.
// Untrusted fixtures are data and are skipped for directives (their front matter is still parsed).

import { readFileSync, existsSync, readdirSync } from 'node:fs';
import { join, dirname, posix } from 'node:path';
import { ROOT, listFiles, readText, Findings, isGenerated, isUntrusted } from './lib.mjs';

const md = await import(join(ROOT, 'site/lib/md.mjs'));
const lint = await import(join(ROOT, 'site/lib/lint.mjs'));
const cfg = JSON.parse(readFileSync(join(ROOT, 'site/course.json'), 'utf8'));

const TAXONOMY = ['hallucinated-operator', 'missing-enabling-condition', 'missing-frame', 'wrong-fairness', 'vacuous-property',
  'over-constrained-init', 'stuttering-blind', 'type-only-invariant', 'refinement-mapping-wrong', 'assumes-fifo',
  'unbounded-model', 'model-too-small', 'deadlock-masked', 'property-not-configured', 'constraint-hides-bug',
  'symmetry-unsound', 'overclaimed-evidence', 'spec-gaming', 'correct'];
const AI_KEYS = { id: 1, kind: 1, verdict: 1, tags: 1, revealed_by: 1, provenance: 1 };
const KINDS = ['spot', 'review', 'claim', 'repair', 'contract', 'summary'];
const REVEALED = ['sany', 'tlc-error', 'violation', 'witness', 'coverage', 'state-count', 'mutation', 'human'];
const FACT_FIELDS = ['verdict', 'violated', 'distinct', 'generated', 'depth', 'trace_states', 'trace_steps'];
const SELF_CLOSING = new Set(['exercises', 'expected']);
const DIRECTIVE_SCOPE = /^(chapters|checkpoints|capstones|drills|solutions)\/|^site\/pages\//;

const f = new Findings('front-matter');

// Taxonomy drift between AUTHORING §7.10 and site/course.json is itself a finding.
const courseTags = new Set(cfg.ai_tags || []);
for (const t of TAXONOMY) if (!courseTags.has(t)) f.error('site/course.json', 0, `ai_tags lacks the §7.10 tag "${t}"`);
for (const t of courseTags) if (!TAXONOMY.includes(t)) f.error('site/course.json', 0, `ai_tags has "${t}", which is not in the §7.10 taxonomy`);

const factsDoc = existsSync(join(ROOT, 'generated/facts.json')) ? JSON.parse(readFileSync(join(ROOT, 'generated/facts.json'), 'utf8')) : {};
const FACTS = factsDoc.facts || {};

const files = listFiles();
const fileSet = new Set(files);
const lessonIds = new Set();
for (const p of files) {
  const m = /^chapters\/(\d\d)-[^/]+\/lessons\/(\d\d)-[a-z0-9-]+\.md$/.exec(p);
  if (m) lessonIds.add(`${m[1]}-${m[2]}`);
}
const chapterMeta = new Map((cfg.chapters || []).map((c) => [c.dir, c]));
let aiCorrect = 0, aiTotal = 0, fmCount = 0;

for (const p of files.filter((x) => x.endsWith('.md'))) {
  const text = readText(p);
  if (text === null) continue;
  const fm = md.parseFrontMatter(text);
  const kind = kindOf(p);
  if (fm.data || fm.errors.length) fmCount++;
  fm.errors.forEach((e) => f.error(p, e.line, e.msg));
  if (!fm.data && kind && kind !== 'other') { f.error(p, 1, `${kind} needs front matter (AUTHORING §7.3)`); }
  if (fm.data) {
    const report = { error: (file, line, msg) => f.error(file, line, msg), warn: (file, line, msg) => f.warn(file, line, msg) };
    const ch = /^chapters\/((\d\d)-[^/]+)\//.exec(p);
    try {
      if (kind === 'chapter README') {
        const meta = chapterMeta.get(ch[1]);
        if (!meta) f.error(p, 1, 'chapter folder is not in site/course.json');
        else lint.lintChapterFrontMatter(fm.data, p, meta, report);
      } else if (kind === 'lesson') {
        lint.lintLessonFrontMatter(fm.data, p, `${ch[2]}-${p.split('/').pop().slice(0, 2)}`, cfg, report);
      } else if (kind === 'exercise README') {
        const d = p.split('/').at(-2);
        const m = /^(\d\d)-ex(\d+)-/.exec(d);
        lint.lintExerciseFrontMatter(fm.data, p, m ? `${ch[2]}-${m[1]}-ex${m[2]}` : `${ch[2]}-mx`, cfg, report);
      } else if (kind === 'AI item README') {
        aiTotal++;
        if (fm.data.verdict === 'correct') aiCorrect++;
        lintAi(p, fm.data, ch[2]);
      } else if (!kind || kind === 'other') {
        if (/^chapters\//.test(p) && !isUntrusted(p)) f.warn(p, 1, 'front matter on a file that has no front-matter schema (§7.3)');
      }
    } catch (e) {
      f.error(p, 1, `front-matter check crashed: ${e.message}`);
    }
  }
  if (DIRECTIVE_SCOPE.test(p) && !isUntrusted(p) && !isGenerated(p)) lintDirectives(p, fm.data ? fm.body : text, fm.data ? fm.bodyLine : 1);
}

// provenance.json next to every AI README.
for (const p of files.filter((x) => /^chapters\/[^/]+\/ai\/[^/]+\/README\.md$/.test(x))) {
  const dir = dirname(p);
  const pj = `${dir}/provenance.json`;
  if (!fileSet.has(pj)) { f.error(pj, 0, 'missing provenance.json (AUTHORING §7.10)'); continue; }
  let j;
  try { j = JSON.parse(readFileSync(join(ROOT, pj), 'utf8')); } catch (e) { f.error(pj, 1, `not valid JSON: ${e.message}`); continue; }
  if (!['curated', 'observed'].includes(j.class)) f.error(pj, 1, 'class must be curated or observed');
  if (!/^\d{4}-\d{2}$/.test(String(j.date || ''))) f.error(pj, 1, 'date must be YYYY-MM');
  if (typeof j.notes !== 'string' || !j.notes.trim()) f.error(pj, 1, 'notes must be a non-empty string');
  if (j.class === 'observed') {
    if (!j.prompt_file || !fileSet.has(`${dir}/${j.prompt_file}`)) f.error(pj, 1, 'observed provenance needs prompt_file naming a committed file');
    if (!j.model_family) f.error(pj, 1, 'observed provenance needs model_family');
  }
  const readme = md.parseFrontMatter(readFileSync(join(ROOT, p), 'utf8')).data;
  if (readme && readme.provenance && j.class && readme.provenance !== j.class) f.error(p, 1, `provenance: ${readme.provenance} but provenance.json says ${j.class}`);
}

if (aiTotal >= 20) {
  const share = aiCorrect / aiTotal;
  if (share < 0.25 || share > 0.30) f.warn('', 0, `${aiCorrect} of ${aiTotal} AI items are verdict: correct (${(share * 100).toFixed(0)} %); §7.10 asks for 25-30 %`);
}

console.log(`front-matter: ${fmCount} files with front matter, ${aiTotal} AI items`);
process.exit(f.finish());

/* ------------------------------------------------------------------ */

function kindOf(p) {
  if (/^chapters\/\d\d-[^/]+\/README\.md$/.test(p)) return 'chapter README';
  if (/^chapters\/\d\d-[^/]+\/lessons\/\d\d-[a-z0-9-]+\.md$/.test(p)) return 'lesson';
  if (/^chapters\/\d\d-[^/]+\/exercises\/[^/]+\/README\.md$/.test(p)) return 'exercise README';
  if (/^chapters\/\d\d-[^/]+\/ai\/[^/]+\/README\.md$/.test(p)) return 'AI item README';
  return null;
}

function lintAi(p, d, nn) {
  for (const k of Object.keys(d)) if (!(k in AI_KEYS)) f.error(p, 1, `unknown front-matter key "${k}" for an AI item`);
  for (const k of Object.keys(AI_KEYS)) if (!(k in d)) f.error(p, 1, `missing front-matter key "${k}"`);
  const folder = p.split('/').at(-2);
  const k = /^(\d+)-/.exec(folder)?.[1];
  if (d.id !== `${nn}-ai${k}`) f.error(p, 1, `id "${d.id}" does not match the folder (expected ${nn}-ai${k})`);
  if (!KINDS.includes(d.kind)) f.error(p, 1, `kind must be one of ${KINDS.join(' | ')}`);
  if (!['flawed', 'correct'].includes(d.verdict)) f.error(p, 1, 'verdict must be flawed or correct');
  if (!Array.isArray(d.tags) || !d.tags.length) f.error(p, 1, 'tags must be a non-empty list');
  else {
    for (const t of d.tags) if (!TAXONOMY.includes(t)) f.error(p, 1, `tag "${t}" is not in the §7.10 taxonomy`);
    if (d.verdict === 'correct' && !(d.tags.length === 1 && d.tags[0] === 'correct')) f.error(p, 1, 'a verdict: correct item has exactly the tag [correct]');
    if (d.verdict === 'flawed' && d.tags.includes('correct')) f.error(p, 1, 'a flawed item cannot carry the tag correct');
  }
  if (!REVEALED.includes(d.revealed_by)) f.error(p, 1, `revealed_by must be one of ${REVEALED.join(' | ')}`);
  if (d.revealed_by === 'human' && Number(nn) >= 2 && Number(nn) <= 5) f.error(p, 1, 'revealed_by: human is forbidden in chapters 02-05 (§7.10)');
  if (!['curated', 'observed'].includes(d.provenance)) f.error(p, 1, 'provenance must be curated or observed');
}

function lintDirectives(p, body, line0) {
  const lines = body.split('\n');
  let fence = null;
  let open = null; // { name, line }
  let inComment = false;
  lines.forEach((raw, k) => {
    const ln = line0 + k;
    if (fence) { if (new RegExp(`^\\s*\\${fence[0]}{${fence.length},}\\s*$`).test(raw)) fence = null; return; }
    const fm = /^\s*(`{3,}|~{3,})/.exec(raw);
    if (fm) { fence = fm[1]; return; }
    let line = raw;
    if (inComment) { if (!line.includes('-->')) return; inComment = false; line = line.slice(line.indexOf('-->') + 3); }
    line = line.replace(/<!--[\s\S]*?-->/g, ' ');
    if (line.includes('<!--')) { inComment = true; line = line.slice(0, line.indexOf('<!--')); }
    const o = /^:::([a-z][a-z-]*)(?:\s+(.*))?$/.exec(line.trim());
    if (o) {
      const [, name, argStr = ''] = o;
      if (!md.DIRECTIVES.includes(name)) f.error(p, ln, `unknown directive :::${name}`);
      if (open) f.error(p, ln, `:::${name} opens inside :::${open.name} (line ${open.line}); directives never nest`);
      const { pos, kv } = md.parseArgs(argStr);
      if ((name === 'math' || name === 'tlc')) {
        if (!kv.src) f.error(p, ln, `:::${name} needs src=<path or URL>`);
        else if (!/^https?:\/\//.test(kv.src)) checkPath(p, ln, kv.src.replace(/#.*$/, ''));
      }
      if (name === 'expected') {
        if (!pos[0]) f.error(p, ln, ':::expected needs a fact key');
        else if (!existsSync(join(ROOT, 'generated/out', `${pos[0]}.txt`))) f.error(p, ln, `:::expected ${pos[0]}: generated/out/${pos[0]}.txt does not exist`);
      }
      if (name === 'reveal' && !pos[0]) f.error(p, ln, ':::reveal needs a commit id');
      if (name === 'fold' && !argStr.trim()) f.error(p, ln, ':::fold needs a title');
      if (!SELF_CLOSING.has(name) && !open) open = { name, line: ln };
      subs(p, ln, argStr);
      return;
    }
    if (/^:::\s*$/.test(line.trim())) {
      if (!open) f.error(p, ln, 'stray ::: with no open directive (:::exercises and :::expected have no body and no closing line)');
      open = null;
      return;
    }
    subs(p, ln, line.replace(/`+[^`]*`+/g, ' '));
  });
  if (open) f.error(p, open.line, `:::${open.name} is never closed`);
  if (fence) f.error(p, line0 + lines.length - 1, 'code fence is never closed');
}

function subs(p, ln, text) {
  for (const m of text.matchAll(/\{\{\s*([a-z]+)\s+([^}]*?)\s*\}\}/g)) {
    const [, kind, rest] = m;
    const parts = rest.split(/\s+/).filter(Boolean);
    if (kind === 'fact') {
      const [key, field] = parts;
      if (!FACT_FIELDS.includes(field)) f.error(p, ln, `unknown fact field "${field}" in {{fact ${rest}}}`);
      else if (!FACTS[key]) f.error(p, ln, `unknown fact key "${key}" (not in generated/facts.json)`);
      else if (FACTS[key][field] === null || FACTS[key][field] === undefined) f.error(p, ln, `fact ${key} has no ${field}`);
    } else if (kind === 'output') {
      if (!existsSync(join(ROOT, 'generated/out', `${parts[0]}.txt`))) f.error(p, ln, `{{output ${parts[0]}}}: generated/out/${parts[0]}.txt does not exist`);
    } else if (kind === 'trace') {
      if (!existsSync(join(ROOT, 'generated/traces', `${parts[0]}.json`))) f.error(p, ln, `{{trace ${parts[0]}}}: generated/traces/${parts[0]}.json does not exist`);
    } else if (kind === 'lesson') {
      if (!lessonIds.has(parts[0])) f.error(p, ln, `{{lesson ${parts[0]}}}: no such lesson`);
    } else {
      f.error(p, ln, `unknown substitution {{${kind} …}} (fact, output, trace, lesson)`);
    }
  }
}

function checkPath(p, ln, src) {
  if (!src) return;
  const fromFile = posix.normalize(posix.join(posix.dirname(p), src));
  const fromRoot = posix.normalize(src.replace(/^\/+/, ''));
  const exists = (x) => fileSet.has(x) || existsSync(join(ROOT, x)) && (readdirSync(join(ROOT, dirname(x))).length > 0);
  if (!exists(fromFile) && !exists(fromRoot)) f.error(p, ln, `src= path does not exist in the repository: ${src}`);
}
