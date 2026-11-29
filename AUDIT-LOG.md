<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Audit log

One entry per lesson, gate and AI item (AUTHORING §11.7), plus entries for infrastructure. A reviewer is named by role, never by name. Builders write entries with the role "builder agent"; a human reviewer later adds a separate "human review" entry and never edits a builder's entry.

Entry format:

```
### <ID or path> · <date> · <role>
Commit: <short SHA, filled in when committed>
- [ ] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar
- [ ] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [ ] originality: written from scratch; sources cited, not copied
- [ ] accessibility
- [ ] privacy: no personal data, no absolute local paths
- [ ] numbers: every count and verdict comes from generated facts
Notes: <lint-allow justifications, known limits>
```

### Infrastructure: engine, tools, repository files · 2026-11-23 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLC behaviour the engine relies on was observed on the pinned jar (message codes by reflection into `generated/tlc-codes.json`; outcomes, traces, lassos, coverage, `-dump dot`, `-simulate`, PlusCal translation and error formats by running fixtures). `./tla selftest` passes 37 of 37 checks.
- [x] framing: prose says "no violation found", never "proves".
- [x] originality: all prose written for this course. `LICENSE` and `LICENSE-TEXT` are the standard MIT and CC BY-NC-SA 4.0 texts.
- [x] accessibility: terminal output never relies on colour alone (every status is a word: ok, FAIL, note); colour is off with `NO_COLOR` or without a terminal.
- [x] privacy: no personal names, handles or emails; no absolute local paths in committed files; the normaliser strips paths, PIDs, hosts and times from generated output.
- [x] numbers: the fixture lesson's numeric answer uses `{{fact}}`; no prose quotes a TLC number.
Notes: `scripts/get-tools.ps1` has not been run on Windows yet (no PowerShell on the build machine); `./tla validate` is a stub for the chapter 14 builder. Both are in DECISIONS.md.

### 00-01 · Predict the balance · 2026-11-23 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check --all` passes; `./tla check 00-01` to `00-04` and `00-ai1` exit 0)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for chapter 00)
- [x] originality: written from scratch for this course; no source text used
- [x] accessibility: tables have headers; the lab has a caption; every fold and reveal is plain prose
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Interleavings lab data is generated from `specs/Transfer.explore.cfg` by `./tla labs`. Final balances in the reveal are written as arithmetic on the named constants (`Start = 100`, `Amt1 = 30`, `Amt2 = 50`). The claim that stress tests may or may not hit the window is stated without any frequency.

### 00-02 · Every interleaving · 2026-11-23 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check --all` passes; `./tla check 00-01` to `00-04` and `00-ai1` exit 0)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for chapter 00)
- [x] originality: written from scratch for this course; no source text used
- [x] accessibility: tables have headers; the lab has a caption; every fold and reveal is plain prose
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: The interleaving and bad-interleaving counts are derived by hand under `lint-allow: number reason=combinatorial derivation…`; both were checked by enumerating paths in the TLC-generated lab data (DECISIONS, chapter 00 item 7). The distinct-state count comes from `{{fact}}`.

### 00-03 · Your first TLC run · 2026-11-23 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check --all` passes; `./tla check 00-01` to `00-04` and `00-ai1` exit 0)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for chapter 00)
- [x] originality: written from scratch for this course; no source text used
- [x] accessibility: tables have headers; the lab has a caption; every fold and reveal is plain prose
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Trace length, step count and distinct-state counts all come from `{{fact}}`/`{{output}}`/`{{trace}}`. The shortest-trace claim is in a `:::tlc` callout tied to the one-worker invocation (§8.3). The Core practice uses `specs/Transfer.equal.cfg`, also through facts.

### 00-04 · How this course works · 2026-11-23 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check --all` passes; `./tla check 00-01` to `00-04` and `00-ai1` exit 0)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for chapter 00)
- [x] originality: written from scratch for this course; no source text used
- [x] accessibility: tables have headers; the lab has a caption; every fold and reveal is plain prose
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: States the AI-use policy and safe-AI checklist of §5.6 with no vendor named, and the private-repository guidance of §5.4/§12.5. The `00-ai1` check output comes from `{{output}}` and `:::expected`.

### 00-ai1 · The agent's transfer · 2026-11-23 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check --all` passes; `./tla check 00-01` to `00-04` and `00-ai1` exit 0)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for chapter 00)
- [x] originality: written from scratch for this course; no source text used
- [x] accessibility: tables have headers; the lab has a caption; every fold and reveal is plain prose
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Provenance `curated`; untrusted banner on every file under `output/`; no URLs, tool-call syntax or instructions to the reader's agent. The agent's nine tests pass (run with Python 3). The fixed `transfer.py` passes the same tests. The solution model passes with witness `AllDone` and full coverage. The never-released-lock claim in `ANSWER.md` was run by hand on the pinned jar (DECISIONS, chapter 00 item 10). The item README contains `./tla check 00-ai1`; see the chapter 00 open question 3 on the fixture lint.

### 03-01 · One command · 2026-11-23 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check --all` passes; `./tla check 03-01` to `03-05`, `03-review`, `03-ai1`, `03-ai2` exit 0)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for chapter 03)
- [x] originality: written from scratch for this course; the jug puzzle's classic source is cited as further reading in the chapter README
- [x] accessibility: tables have headers; every fold and reveal is plain prose; terminal output is quoted as generated text, never as colour
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts used: `KitchenMeasures` and `KitchenMeasures.initnext` distinct counts, through `{{fact}}` and `{{output}}`. The SANY claims (undefined name, operator arity, level errors such as a double prime) were each run on the pinned jar. The `@expect` header explanation matches engine behaviour (DECISIONS, engine item 7).

### 03-02 · Your first counterexample · 2026-11-23 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check --all` passes; `./tla check 03-01` to `03-05`, `03-review`, `03-ai1`, `03-ai2` exit 0)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for chapter 03)
- [x] originality: written from scratch for this course; the jug puzzle's classic source is cited as further reading in the chapter README
- [x] accessibility: tables have headers; every fold and reveal is plain prose; terminal output is quoted as generated text, never as colour
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: The shortest-trace claim sits in a `:::tlc` callout tied to the one-worker invocation (§8.3) and `KitchenMeasures.neverfive.cfg`. The recipe is paraphrased without numbers; its states and steps come from `{{fact}}` and `{{trace}}`. Lab data: `labs/data/trace-theater/03-meet-tlc/specs/KitchenMeasures.neverfive.json`, generated by `./tla labs`.

### 03-03 · Break it on purpose · 2026-11-23 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check --all` passes; `./tla check 03-01` to `03-05`, `03-review`, `03-ai1`, `03-ai2` exit 0)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for chapter 03)
- [x] originality: written from scratch for this course; the jug puzzle's classic source is cited as further reading in the chapter README
- [x] accessibility: tables have headers; every fold and reveal is plain prose; terminal output is quoted as generated text, never as colour
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: `MergedKitchen.cfg` was run: no violation in zero distinct states, every action reported as never firing. The claim that TLC refuses only a literal `FALSE` `Init` was observed on the pinned jar ("The spec is trivially false because Init is false.", from the 03-05-ex3 starter). The witness wrapper description matches the files `./tla` writes under `.tla-out/work/`.

### 03-04 · Reading the numbers · 2026-11-23 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check --all` passes; `./tla check 03-01` to `03-05`, `03-review`, `03-ai1`, `03-ai2` exit 0)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for chapter 03)
- [x] originality: written from scratch for this course; the jug puzzle's classic source is cited as further reading in the chapter README
- [x] accessibility: tables have headers; every fold and reveal is plain prose; terminal output is quoted as generated text, never as colour
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: `lint-allow: number` twice, both justified: the distinct counts of `KitchenMeasures` (from `EmptyOrFull`) and `Thermostat` (five temperatures, two heater positions) are derived from the named constants and printed next to the `{{fact}}` values they must equal; a third marker covers the general rule "k − 1 steps". The reordered-`Next` fold was observed from a scratch copy (DECISIONS, chapter 03 item 11).

### 03-05 · TypeOK, and the check you didn't configure · 2026-11-23 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check --all` passes; `./tla check 03-01` to `03-05`, `03-review`, `03-ai1`, `03-ai2` exit 0)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for chapter 03)
- [x] originality: written from scratch for this course; the jug puzzle's classic source is cited as further reading in the chapter README
- [x] accessibility: tables have headers; every fold and reveal is plain prose; terminal output is quoted as generated text, never as colour
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Milestone 2. Every run quoted (drifting, stuck, masked, assume, level, print, assert) is a committed cfg in `specs/` with its own fact. M8 is in a `:::tlc` callout: results are stated as "no violation found in the model with these constants".

### 03-review · Review the ice maker · 2026-11-23 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check --all` passes; `./tla check 03-01` to `03-05`, `03-review`, `03-ai1`, `03-ai2` exit 0)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for chapter 03)
- [x] originality: written from scratch for this course; the jug puzzle's classic source is cited as further reading in the chapter README
- [x] accessibility: tables have headers; every fold and reveal is plain prose; terminal output is quoted as generated text, never as colour
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Config-side flaw (`deadlock-masked`) per §7.9: the teammate's cfg passes with coverage and a witness, `IceMaker.fixed.cfg` reports the deadlock, and the solution passes both. `PR.md` does not hint at the flaw.

### 03-ai1 · Type-only safety · 2026-11-23 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check --all` passes; `./tla check 03-01` to `03-05`, `03-review`, `03-ai1`, `03-ai2` exit 0)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for chapter 03)
- [x] originality: written from scratch for this course; the jug puzzle's classic source is cited as further reading in the chapter README
- [x] accessibility: tables have headers; every fold and reveal is plain prose; terminal output is quoted as generated text, never as colour
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Provenance `curated`; untrusted banner on every file under `output/` (placement in DECISIONS, chapter 03 item 6). No URLs, tool-call syntax or instructions to the reader's agent in the fixture. `./tla ai-check` shows `TypeOK` letting the "depart with the door open" mutant survive; `DoorSafe` kills it in the repaired spec. Tag `type-only-invariant`; revealed by mutation, a tool (§7.10 forbids `human` here).

### 03-ai2 · A heat pump, and a claim to check · 2026-11-23 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check --all` passes; `./tla check 03-01` to `03-05`, `03-review`, `03-ai1`, `03-ai2` exit 0)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for chapter 03)
- [x] originality: written from scratch for this course; the jug puzzle's classic source is cited as further reading in the chapter README
- [x] accessibility: tables have headers; every fold and reveal is plain prose; terminal output is quoted as generated text, never as colour
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Provenance `curated`, verdict `correct`; untrusted banner on every file under `output/`. Every sentence of the canned message was checked: the pass, the coverage, both witnesses, and the liveness caveat (`<>Heating` violated without fairness, run from a scratch copy). The answer's account of each mutation survivor was checked against `./tla ai-check` and, for dropped disjuncts, against runs with deadlock checking on.

### 03-gate · The coin box · 2026-11-23 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check --all` passes; `./tla check 03-01` to `03-05`, `03-review`, `03-ai1`, `03-ai2` exit 0)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for chapter 03)
- [x] originality: written from scratch for this course; the jug puzzle's classic source is cited as further reading in the chapter README
- [x] accessibility: tables have headers; every fold and reveal is plain prose; terminal output is quoted as generated text, never as colour
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: The reference passes all seven gate steps in `./tla check --all`: hidden invariants hold, every action fires, three hidden witnesses are reached, and the reference `Safety` kills all five hand mutants and the one killable systematic mutant. The README's interface table matches the engine's derived interface (variables, constants, `vars`, `Init`, `Next`, `Spec`, `TypeOK`, three actions, `Safety`).

### 03-gate-twin · The parking meter · 2026-11-23 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check --all` passes; `./tla check 03-01` to `03-05`, `03-review`, `03-ai1`, `03-ai2` exit 0)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for chapter 03)
- [x] originality: written from scratch for this course; the jug puzzle's classic source is cited as further reading in the chapter README
- [x] accessibility: tables have headers; every fold and reveal is plain prose; terminal output is quoted as generated text, never as colour
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Isomorphic to 03-gate in another domain. The reference passes all seven gate steps; five hand mutants, each the twin of a 03-gate mutant, are all killed by the reference `Safety`. The README's interface table matches the engine's derived interface.

### Chapter 00 review round (pedagogy, YouTube, safety, tla-verify) · 2026-11-25 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check --all` 96 of 96; `./tla check 00-01` to `00-04` and `00-ai1` exit 0; `./tla selftest` 39 of 39)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint: 0 errors)
- [x] originality: all new and changed prose written for this course
- [x] accessibility: folds and reveals stay plain prose; the new 00-01 counterexample block is generated text, not colour
- [x] privacy: no personal data, no absolute local paths (chapter, solutions and `generated/out` scanned)
- [x] numbers: every count and verdict comes from generated facts; the exceptions are under `lint-allow` markers with sources (DECISIONS, chapter 00 items 7, 12 and 13)
Notes: Every BLOCKER, MAJOR and MINOR was applied, with three exceptions. Pedagogy finding 6 (MAJOR, misconception tags) needs a file outside this scope, and the reviewer addressed it to the orchestrator. For tla-verify finding 3 (MAJOR), `@goal` stays, because §7.10 requires it, and the gaming move is checked in CI instead (DECISIONS, chapter 00 item 15). Safety finding 4 (MAJOR) is recorded as a proposed arbitration, as the reviewer asked. Fixes, by theme:
- Wrong statements corrected: the 00-03 fold premise ("only one transfer has finished"), the 00-02 three-step window ("both reads before either debit"), TLC enumerating states rather than orders (00-01, 00-02, HINTS), breadth-first search versus the one-worker shortest-trace guarantee (00-03, CONCEPTS), and error versus violation, which TLC's raw log prints under "Error:" for both (00-03 commit a, card 00-03-b, CONCEPTS).
- Deadlock masking in the 00-ai1 solution: the solution spec has a `Finished` disjunct and keeps deadlock checking on. Committed broken fixes `TransferLockLeak` and `TransferHalfRelease` (`@expect: deadlock`) and `TransferHalfRelease.masked.cfg` (`@expect: pass`) show which check catches what. `ANSWER.md` no longer claims more than the run shows.
- Spec gaming: `TransferGamed.cfg` keeps the "delete the invariant" result checked. 00-04 has a second COMMIT on it, and the item README warns about it.
- Hand-typed trace order: the prose no longer names which transfer reads first. `solutions/…/specs/MCTransferTrace.cfg` checks the rest of the description against every shortest violating run. Scratch mutants of its invariant and of its level bound both fail.
- Pedagogy: a counterexample in lesson 1, rebuilt distractors (00-01 a, 00-02 a, 00-03 b as a 4/5/6/7 choice), a second COMMIT in 00-04, faded Warm-ups in 00-02 and 00-04, the suite described before 00-01 b, a gloss on `EXCEPT` and `UNCHANGED`, and real TLC lines from `generated/out` in every "Real mistakes" list.
- Safety: dev-container advice in the 00-04 checklist and the item README, warnings next to `CHECK_DEADLOCK FALSE` in `Transfer.explore.cfg` and in lesson 00-03, and `@goal` explained as the solution's.
Deferred, outside this builder's scope:
- New misconception tags in `site/misconceptions.json`, with exact entries and retag lines (DECISIONS, chapter 00 open question 1). Until they are added, the chapter uses existing tags.
- The AI-fixture lint scope and the `AGENTS.md` wording (open question 3).
- An engine guard against edited checks (open question 4).
- A `provenance.json` exemption in the SPDX checker (item 16).

### Chapter 03 review round (pedagogy, YouTube, safety, tla-verify) · 2026-11-27 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check --all` 115 of 115; `./tla check 03-01` to `03-05`, `03-review`, `03-ai1`, `03-ai2` exit 0; `./tla selftest` 39 of 39; `facts --check`, `gen --check`, `labs --check` fresh)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint: 0 errors; the 9 warnings are recall ids from unbuilt chapters and `START.md`)
- [x] originality: all new and changed prose written for this course
- [x] accessibility: new folds and tables stay plain prose with headers; terminal output is generated text, never colour
- [x] privacy: no personal data, no absolute local paths (chapter, solutions, `generated/out`, DECISIONS and AUDIT-LOG scanned)
- [x] numbers: every count and verdict comes from generated facts; the exceptions are the three `lint-allow: number` markers in 03-04 (two derivations from the constants and the rule "k − 1 steps"), each next to the fact it predicts (DECISIONS, chapter 03 item 10)
Notes: Every BLOCKER and MAJOR was applied; MINORs were applied except where noted. Fixes, by theme (DECISIONS, chapter 03 items 14 to 25):
- The false "one state earlier" claim in 03-05-ex1: the starter's `Cool` is guarded by `heater # "on"`, so the misspelt value travels before the deadlock. The lesson states the gap only through the starter's and the solution's `trace_states` facts.
- Time budget: Warm-ups are 5 minutes and Cores 8; lesson `minutes` are 42, 44, 45, 44 and 45. The 03-05 debugging aids moved into a fold, and `ASSUME` moved into 03-01.
- Learner-written predicates: course companion cfgs that must pass (`02-ex1` grader, `02-ex2` `MCKitchenMeasures`, `03-ai1` `MCLiftDoor`, `05-ex2` grader), `EmptyOrFull` checked before `NeverFive` in 03-03-ex2, and `@coverage: Fill Freeze Harvest Scoop` in `IceMaker.fixed.cfg`. Every wrong answer the reviewers tried was rerun on a scratch copy and now fails.
- Hand-run claims committed as models: `ReorderedKitchen`, `KitchenMeasures.typeok`, four `MCHeatPump` drop-one-action cfgs and `MCHeatPump.live`. This corrects the 03-04, 03-ai2 and 03-04-ex2 entries above: when they were written, those claims rested on scratch runs, and the 03-04 derivations were under `lint-allow` markers, not facts.
- Wording corrected to what TLC and `./tla` actually print: deadlock as "no `Next` step, only stuttering", `TLCGet("level")`, `PrintT`, the depth bound, the `Init` refusal rule, the merge story, "an equivalent formula", the three-row table of what TLC checks, quoted `./tla` lines in place of a "coverage line" that does not print, and the `raw log:` line that `{{output}}` omits.
- Pedagogy: M8 distractor in 03-05 a, a second distractor in 03-03 b, a depth number commit in 03-04 b, balanced option lengths, states-versus-steps feedback in 03-02 b, weak and strong witnesses in 03-03-ex2, the parity hint moved to HINTS, hint 3s that stop at the shape, gate prose that no longer gives `Safety` away, recall lists with a card from far back, specific "Read more" sources, and a README under 500 words.
- Safety: review-variant untrusted banners in `review/`, a course-task first line in `REVIEW.md`, no `CHECK_DEADLOCK FALSE` in the reference `IceMaker.cfg`, a data-leakage sentence under milestone 2, and "no state in this model breaks your claim" framing.
Declined, with reasons (DECISIONS item 23): `03-ai1` keeps `revealed_by: mutation`, and the `03-05-ex2` g1 placeholder stays a bare `\* GAP` line, because a placeholder that fails would change the starter outcome the lesson relies on. The grader cfg enforces the spec fix.
Deferred, outside this builder's scope: engine output changes (YouTube 2 and 16, tla-verify 6; DECISIONS open question 7), an absolute `close` band for small number answers (open question 6), local misconception tags including `states-vs-steps` (open question 4), the AI-fixture lint scope for `review/` and item READMEs (open question 5), the banner-position ruling (open question 1), and the `provenance.json` SPDX exemption (chapter 00 item 16).

### Site: chapters 00 and 03 rendered, Trace Theater, Interleaving Explorer · 2026-11-27 · builder agent
Commit: (filled in when committed)
- [x] semantics: lab data comes from `./tla labs` on the pinned jar (`./tla labs --check`: both models fresh); the parser corpus is real TLC output (plain, `-tool`, `-dumpTrace json`, dot with ALIAS) from the pinned jar.
- [x] framing: lab text says "no violation found" and "evaluated by TLC"; no "proves".
- [x] originality: all code and prose written for this course; the `Lantern` fixture spec is original.
- [x] accessibility: both labs work from the keyboard (arrows, Home/End, Enter, "/"), announce through the lab's `aria-live` status, mark state by shape and word as well as colour, keep 44 px targets, and fall back to the static SVG and table without JS. Checked at 1280 px and 390 px, light and dark, under the real CSP: no console errors, no horizontal page scroll.
- [x] privacy: nothing is uploaded; dropped files are read in a Worker. The corpus is scrubbed of local paths (the regen script refuses to write one).
- [x] numbers: lab counts are computed from TLC's graph at view time; no prose number was added.
Notes: chapter 00's captions promise bad-leaf marks that need a content change (DECISIONS.md, site builder part two, open questions).


### Supervisor walkthrough: chapters 00 and 03, engine verdict wording, gate step 6 · 2026-11-27 · supervisor agent
Commit: (filled in when committed)
- [x] semantics: every command in 00-01 to 03-05 run as a learner would, on the repository and on a scratch learner copy (correct, wrong and marker-left answers to 03-01-ex1; the gate skeletons). After the engine changes: `./tla selftest` 40 of 40, `./tla check --all` 115 of 115, `facts --check`, `gen --check` and `labs --check` fresh.
- [x] framing: no new claims; changed sentences describe what `./tla` prints, quoted from real runs.
- [x] originality: all changed text written for this course.
- [x] accessibility: lab note shortened; built pages checked at 1280 px and 390 px with no console errors.
- [x] privacy: no absolute local paths or names in changed files; browser snapshots deleted from the repository.
- [x] numbers: no number added to prose.
Notes: DECISIONS, "Course supervisor" items 1 to 5. Engine changes make verdict lines stricter, never weaker.

### 01-01 · A state is a snapshot · 2026-11-27 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check 01-01` exits 0: `DialLock.cfg` and `DialLock.real.cfg` meet `pass` with full coverage and the `OpenOffCode` witness); the builder model `DialLock.json` has the same reachable set as its twin in TLC's dump (scratch cross-check, DECISIONS chapter 01 item 4)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for this lesson)
- [x] originality: written from scratch for this course; the lock, its code and the program are the course's own
- [x] accessibility: tables have headers; the lab has a caption; every fold and reveal is plain prose; states are written as text, never colour alone
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count comes from generated facts
Notes: the reveal derives the ten-digit lock's count as a product of domain sizes under `lint-allow: number reason=product of the domain sizes…`, next to the `{{fact}}` that confirms it. The `:::math` callout's remark that a state formally assigns every variable name a value is from TLA+'s published semantics (Specifying Systems, chapter 2).

### 01-02 · Steps and the state graph · 2026-11-27 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check 01-02` exits 0: `TinyLock.cfg` and `LooseTinyLock.cfg` meet `pass` with full coverage and witnesses); the builder model `TinyLock.json`, and the same model with the Core edit applied, match their twins' reachable sets
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for this lesson)
- [x] originality: written from scratch for this course
- [x] accessibility: tables have headers; the lab has a caption; the hand-drawing task is described in words, step by step
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and depth comes from generated facts
Notes: the description of "generated" as arrows followed plus the start matches the facts for `TinyLock` (generated = edges + one initial state, checked against the scratch BFS edge count). Arrow counts per state in the fold were read off TLC's dot dump.

### 01-03 · Behaviors are infinite · 2026-11-27 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check 01-03` exits 0: `PrintJob.cfg` and `CancellablePrintJob.cfg` meet `pass` with full coverage and witnesses; `PrintJob.deadlock.cfg` meets `deadlock`, trace ending at done); `PrintJob.json` and its Core edit match their twins' reachable sets
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for this lesson)
- [x] originality: written from scratch for this course; the print job and the camera analogy are the course's own
- [x] accessibility: tables have headers; the lab has a caption; every fold and reveal is plain prose
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count comes from generated facts; the deadlock trace is quoted through `{{output}}`
Notes: covers M2 and M3 (§4.1). Creates recall cards `01-03-a` and `01-03-b`, which chapter 03 already recalls. The lasso fold does not claim every behavior is a lasso: its counterexample uses stuttering in the print job's own graph. `CHECK_DEADLOCK FALSE` in two cfgs carries a reason about the system (BUILDER-NOTES rule 9). The forward reference to TLC printing lassos rests on the site builder's observation of `Back to state` on the pinned jar (DECISIONS, site builder part two item 16).

### 01-04 · A spec is a filter · 2026-11-27 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check 01-04` exits 0: `TrafficLight.cfg`, `CarelessTrafficLight.cfg` and `DialLock.cfg` meet `pass` with full coverage and witnesses; `TrafficLightStarter.cfg` meets `deadlock`); `TrafficLight.json`, `TrafficLightStarter.json` and the Core edit match their twins' reachable sets
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for this lesson); "nobody walks on green" is stated as argued, not checked
- [x] originality: written from scratch for this course
- [x] accessibility: tables have headers; the lab has a caption; behaviors are written as text (`red/off`), never colour alone
- [x] privacy: no personal data, no absolute local paths; YOUR SYSTEM repeats the private-repository and identifier-stripping guidance
- [x] numbers: every count comes from generated facts
Notes: milestone 1 (§5.4). The four behaviors of commit a were judged against the finished model's graph; exactly one is allowed. The fold on stuttering forever foreshadows chapters 09 and 10 without teaching fairness.

### Builder models `labs/models/state-graph/*.json` (chapter 01) · 2026-11-27 · builder agent
Commit: (filled in when committed)
- [x] semantics: each of the five models has a TLA+ twin named in its `twin` field; a scratch BFS of each model and TLC's `-dump dot` of its twin give equal reachable sets on the pinned jar
- [x] framing: descriptions state what each model does, nothing more
- [x] originality: the course's own models
- [x] accessibility: not applicable (data files)
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: no counts in the files
Notes: schema `state-graph-model/1`, defined in DECISIONS (chapter 01 builder item 2). The CI cross-check is still to be built (chapter 01 open question 2).

### Checkpoint CP1 (after chapter 04) · 2026-11-27 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in scope run with `./tla check` on the pinned jar (21 of 21 meet their `@expect`/`@goal`); `./tla check --checkpoint 1` and `--twin` on the skeletons exit 1 with no mutant named; the reference specs, copied into a scratch learner folder, pass all seven grader steps (6 of 6 hand mutants, 4 of 4 killable systematic mutants, each); three wrong `Safety` answers fail with the expected mutants named; `./tla facts --only checkpoints/CP1` then `facts --check --only checkpoints/CP1` fresh; `./tla gen` up to date
- [x] framing: no "proves" or "guarantees"; passes are worded as "no violation found" (prose scanned for the §2 banned words)
- [x] originality: all specs, domains (bike dock, laptop lockers, parcel locker, handbook page, two tills, two scanners) and prose written for this course
- [x] accessibility: plain markdown with header rows on every table; the only rendered page (the README) adds no new elements
- [x] privacy: no personal data, no absolute local paths in checkpoint or solution files
- [x] numbers: the two golden-trace tables are copied from `generated/traces/`; every claim about TLC or SANY output points at a committed cfg; the time estimates are hand-written per part, as in the gate READMEs (DECISIONS, CP1 item 11)
Notes: DECISIONS, "Checkpoint CP1 builder", items 1 to 11 and two open questions (`AGENTS.md` untrusted list, checkpoint IDs). Site build: no errors from CP1; two warnings for links to `chapters/02-…/README.md` and `chapters/04-…/README.md`, which those chapters' builders have not written yet.

### Checkpoint CP1 (after chapter 04), review round 1 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in scope run with `./tla check` (40 of 40 meet their `@expect`/`@goal`; the two `Hidden.cfg` files are checked only through the grader, as `--all` does); `--checkpoint 1` and `--twin` on the skeletons exit 1 with no mutant named; both references, laid over a scratch learner folder, print "gate passed" (6 of 6 hand mutants, 4 of 4 killable systematic mutants each) and meet all four folder cfgs; the reviewer's three wrong specs fail step 3; a `>=` `Safety` fails in about 11 s naming M2 and M3; three wrong `OneAtATime` answers and a typed-in `Safety` each fail a folder cfg; the overlay rule holds for the four GAP files; `./tla facts --only checkpoints/CP1` then `facts --check --only checkpoints/CP1` fresh; `./tla gen` run
- [x] framing: "TLC found no violation … in this one-door model" with what the model leaves out; no "proves", "guarantees" or "exactly once"; `node scripts/ci/prose-lint.mjs` reports nothing for CP1
- [x] originality: new models (lift, stuck lift, capped queue, shop, shortcuts, review alternatives) and prose written for this course
- [x] accessibility: plain markdown, header rows on every table; site build reports no error or warning for CP1 (the two missing-README link warnings are gone)
- [x] privacy: `pii-scan` clean; no absolute local paths or personal names in changed files
- [x] numbers: trace tables compared cell by cell with `generated/traces/` (match); state indices in answers carry `lint-allow: number` markers with a reason; every claim about TLC or SANY output points at a committed cfg
Notes: DECISIONS, "Checkpoint CP1 builder: review round 1", items 1 to 10 and five open questions. Declined in part: a structurally different twin (§5.2 asks for an isomorphic one; the grader's constants changed instead).

### 02-01 · Primes · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check 02-01` to `02-04`, `02-review` and `02-ai1` exit 0; every cfg under the chapter and its solutions meets its `@expect`)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for chapter 02)
- [x] originality: written from scratch for this course; *Specifying Systems* is cited as further reading in CONCEPTS, not used as a source
- [x] accessibility: tables have headers; the lab has a caption and a text view; every fold and reveal is plain prose
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts: `specs/HourClock` distinct and output; `specs/MirroredClock` expected output. The raw-log message "the identifier hour is either undefined or not an operator" is the `@expect` regex of `MirroredClock.cfg`, so the engine confirms it on every run. Clock-face hours in tables carry `lint-allow` markers (values, not counts).

### 02-02 · UNCHANGED and the frame · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 02-01; `ForgetfulAlarm.cfg` expects `error not completely specified`, `LooseAlarm.cfg` the violation of `RingsAtSeven`
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course
- [x] accessibility: tables have headers; the lab has a caption; folds are plain prose
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts: `LooseAlarm.explore` and `AlarmClock` distinct, `LooseAlarm` trace_states and trace_steps. The math/TLC callout pair is M4 (§4.1). The loose clock's shortest violation is unique (only a `Tick` to "ringing" from the initial state breaks `RingsAtSeven` in one step), so the fold's description holds for every shortest trace.

### 02-03 · Or means "may" · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 02-01; `TrafficLight` has chapter 01's actions and reachable set (DECISIONS, chapter 02 item 1)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course
- [x] accessibility: tables have headers; the lab has a caption and a text view
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts: `TrafficLight` and `DialLock` distinct (the number commit's answer). `DialLock` is chapter 02's variant of chapter 01's lock and is described as such (DECISIONS, chapter 02 item 2). The band for 10 % around the answer admits the likeliest off-by-one (forgetting the open state).

### 02-04 · Just enough logic · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 02-01; `CheckFirstClock` and `PositiveFirst` expect the "undefined" error, `CheckSecondClock`, `PositiveSecond`, `ImpliedClock`, `RangeFirstClock` and `DialLockExists` pass, `GappyClock` expects "not completely specified"
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course
- [x] accessibility: the connective table has headers; the review lab has a caption and a text view
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts: `CheckSecondClock`, `ImpliedClock`, `DialLock`, `DialLockExists`, `RangeFirstClock` distinct, `GappyClock` trace_states. The 54 type-correct lock states carry a `lint-allow` marker as a derivation from `TypeOK`'s domains, next to the reachable-count fact. 04-ex2's wrong answers (`\/` for `/\`, two wheels, the reversed implication) were run on a scratch copy and fail its cfgs.

### 02-review · Review the junction lights · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `review/TrafficLight.cfg` passes as the teammate claims (coverage full, both witnesses); the fix passes with `OneRoadRed`; `TeammateLight.cfg` shows the violation; the only shortest trace is `NSGo` then `EWGo` (`NSGo` needs `ew = "red"`)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course
- [x] accessibility: the graph is in 02-04's lab with a text view; the task is plain numbered prose
- [x] privacy: no personal data, no absolute local paths; the teammate is named by role
- [x] numbers: the task asks for counts from `./tla`; the answer's five-state count is the fixed spec's distinct count in `generated/facts.json`
Notes: Graph-based, `@expect: pass` (§7.9 chapter 02 exception). The flaw (a missing guard in `EWGo`) differs from 01-04's Core. Untrusted banners on `PR.md`, `TrafficLight.tla` and `TrafficLight.cfg`; `REVIEW.md` says in its first line that it is the course task.

### 02-ai1 · Spot the hallucination · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: each flawed snippet's `@expect` names its SANY or TLC error and each fix in `solutions/…/output/` passes with full coverage and its witness; the two correct snippets pass with full coverage and their witnesses; the SANY and TLC messages in `ANSWER.md` were compared with the raw logs
- [x] framing: no "proves", "guarantees" or similar; no claim about how often models make these mistakes
- [x] originality: all eight snippets and the message are hand-written (`provenance: curated`)
- [x] accessibility: plain markdown; `snippets.json` is data for the plausible-lie lab, whose UI is the labs builder's
- [x] privacy: no personal data, no vendor or model names
- [x] numbers: no counts in prose beyond the six-of-eight split the task defines
Notes: Every file under `output/` starts with the untrusted banner (after the `@expect` header in cfgs). `revealed_by: sany` is the item's headline; per-snippet values are in `snippets.json`. `Doorbell`'s summary location is `0:0` (DECISIONS, chapter 02 open question 1), so the prose cites line 15 from the raw log.

### 05-01 · Sets and quantifiers as queries · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check 05-01` to `05-05`, `05-mx`, `05-review`, `05-ai1` exit 0; `./tla check --all` on a scratch root holding only chapter 05 and its solutions: 107 of 107 checks)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint: no errors or warnings for chapter 05)
- [x] originality: written from scratch for this course
- [x] accessibility: tables have headers; folds and reveals are plain prose; terminal output is quoted as generated text
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts used: `SeatBooking` (trace), `SeatBooking.typeok` and `GuardedSeatBooking` distinct counts. One `lint-allow: number` marker for the 2 × 2 × 2 × 2 and 3 × 3 derivations, next to the facts that confirm them. The paragraph on `\A g, h` picking the same guest twice is a claim about the logic, with no TLC run behind it.

### 05-02 · Functions are total maps · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 05-01; `MCSeatChart` (every function in `[Seats -> Guests \cup {Free}]` as initial states) backs the count of the function set, and `02-ex2`'s starter backs the quoted "Attempted to apply function" message
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course
- [x] accessibility: the state-space lab has a caption and a static SVG fallback; the lesson's reveals do not depend on it
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts used: `MCSeatChart` and `SeatChart` distinct counts, `SeatChart.neverfull` trace. One `lint-allow: number` marker for 4 × 4 × 4, next to reveal a's fact. The claim that `Init == seat \in [Seats -> …]` is well-formed rests on `MCSeatChart.tla`, which is that spec and parses.

### 05-03 · Records, sequences, SUBSET · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 05-01; the record-membership error is the `03-ex1` starter's committed verdict; the "not enumerable" `Seq` claim is the `03-ex3` starter's committed outcome
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course; *Specifying Systems* cited for sequences
- [x] accessibility: as 05-01
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts used: `Permissions` trace and the `03-ex1` starter verdict. "2 to the power |S|" and "over a thousand" for ten rights are derivations about `SUBSET`, not TLC counts, and sit in sentences without a count word.

### 05-04 · CHOOSE is deterministic · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 05-01; `ChosenDelivery` (pass), `AnyDelivery` (violation), `InventoryLedger` (pass), `UndeclaredTotal` (SANY "Unknown operator"), `RunawayTotal` (StackOverflowError) each have a committed `@expect`
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course
- [x] accessibility: as 05-01
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts used: `ChosenDelivery` and `InventoryLedger` distinct counts, `AnyDelivery` trace. One `lint-allow: number` marker for 4 × 4 (two bins, 0 to `Cap`), next to the fact. Which size TLC's `CHOOSE` picks is derived from the verdict in a fold, not from TLC internals.

### 05-05 · Constants and model values · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 05-01; `SentinelChart` (violation TypeOK), `SentinelChart.notype` (pass, model value compared with 0 without error), `SeatChart.samefree` (initial-state violation), `05-ex2`'s starter (string compared with a number: error), `05-ex1`'s solution (assumption error with line and column)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course
- [x] accessibility: as 05-01
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: M9 callout placed here as §4.1 requires. Facts used: `SentinelChart` trace, `SentinelChart.notype` and `SeatChart` distinct counts. The `ASSUME` examples in IN YOUR EDITOR avoid the Warm-up's answer.

### 05-review · Review the quorum commit · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the teammate's cfg (one replica) passes with full coverage and the witness; `QuorumCommit.three.cfg` expects `violation Durable`; the solution's fix passes both
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course
- [x] accessibility: plain prose and code
- [x] privacy: no personal data; the teammate is "a teammate on the storage team"
- [x] numbers: no hand-typed counts
Notes: `PR.md`, the spec and both cfgs carry the review banner; `REVIEW.md` says in its first line that it is the course task.

### 05-ai1 · In versus subset · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `FeatureFlags.cfg` expects `pass` with goal `violation NoConflict`; the course-written `output/MCFeatureFlags` passes with `TwoFlagsOn` reached; the solution's `output/` and `fixed/` cfgs meet their goals
- [x] framing: the message's claim is quoted as the AI's, never endorsed
- [x] originality: curated, hand-written in the style of model output (`provenance.json`)
- [x] accessibility: plain prose and code
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: the predicted count is the learner's; the README asks them to compare TLC's counts, which it prints
Notes: `revealed_by: state-count`, a tool-revealed flaw as decision 20 requires before chapter 06. Every file under `output/` begins with the untrusted banner (after the `@expect` header in cfgs).

### 05-gate · Meeting rooms · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the skeleton expects `error Init is false` and `./tla check --gate 05` exits 1 on it without naming a mutant; the reference passes every gate step (scratch-root `check --all`), and the reference `Safety` kills all six hand mutants
- [x] framing: the requirement is the manager's sentence; `Safety` is not given away
- [x] originality: written from scratch for this course
- [x] accessibility: the interface is a table with headers
- [x] privacy: no personal data
- [x] numbers: no hand-typed counts
Notes: Each `WHAT.md` is one line in a teammate's voice. `Hidden.cfg` reports a parse error when checked on its own, as chapter 03's does; it runs only through `--gate`.

### 05-gate-twin · Library loans · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 05-gate, with `./tla check --gate 05 --twin`
- [x] framing: as 05-gate
- [x] originality: written from scratch for this course
- [x] accessibility: as 05-gate
- [x] privacy: no personal data
- [x] numbers: no hand-typed counts
Notes: Same shape as the gate (a function of two arguments plus a function to sets), different domain; six hand mutants.

### 11-01 · One system, three granularities · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (every cfg under `chapters/11-refinement` and `solutions/chapters/11-refinement` meets its `@expect`, 60 of 60 outside the gate's `Hidden.cfg`; `./tla check 11-01` to `11-05`, `11-review`, `11-ai1`, `11-ai2`, `11-mx` exit 0; `./tla check --all` on a scratch root holding only chapter 11: 110 of 110)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint: no chapter 11 errors or warnings)
- [x] originality: written from scratch for this course; the key-value store, the maps analogy and every spec are the course's own
- [x] accessibility: tables have headers; folds and reveals are plain prose; output is quoted as generated text
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count comes from `{{fact}}` or `{{output}}`
Notes: Facts used: `AtomicKV`, `ReplicatedKV`, `01-ex1`'s crash-free `MCReplicatedKV` and the reference `TwoCopyKV`/`MCTwoCopyKV` distinct counts. The `:::lying` claim (the crash adds behaviors, not states, to `TwoCopyKV` but adds states to `ReplicatedKV`) rests on those four committed models. RECALL now lists `04-04-b` (DECISIONS, chapter 11 item 4).

### 11-02 · The one-line intent · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 11-01
- [x] framing: as 11-01
- [x] originality: as 11-01
- [x] accessibility: as 11-01
- [x] privacy: as 11-01
- [x] numbers: as 11-01
Notes: `MCReplicatedKV` passes with `ShadowFull` reached; `MCReplicatedKV.initinv.cfg` commits the `:::lying` claim (the state-level `PROPERTY` warning's advice, taken, fails after the first applied write). Warm-up `02-ex1` (delete) and Core `02-ex2` (lock intent, checked from both sides: `MCLockServer` must pass and `AtomicLock`'s own cfg must reject a steal). The too-strong intent ("never written again") is argued in prose, not claimed as a TLC result.

### 11-03 · Refinement mappings · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 11-01
- [x] framing: as 11-01
- [x] originality: as 11-01; the alternating bit protocol is the classic one, specified here in the course's own modules
- [x] accessibility: as 11-01; the mapping table has a header row
- [x] privacy: as 11-01
- [x] numbers: as 11-01
Notes: M16 `:::math` callout with `src=specs/MCAlternatingBit.tla`. The equal distinct counts of `AlternatingBit` and `MCAlternatingBit` are both quoted as facts; `InFlightABP` commits distractor y (fails at the first step). Stretch `03-ex3` is the TaskBoard-as-queue refinement (DECISIONS, chapter 11 item 3).

### 11-04 · Break the mapping, read the trace; stuttering pays off · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 11-01
- [x] framing: as 11-01
- [x] originality: as 11-01
- [x] accessibility: as 11-01; the filmstrip has a caption and a static fallback
- [x] privacy: as 11-01
- [x] numbers: as 11-01
Notes: `BackupShadowKV` fails `KVStep` at the backup crash; the sync before it is accepted as a one-key write (the `:::lying` card). `LockstepKV` is the step-locked encoding §4.2 asks for: `CKStep` fails on the first step. Every shortest trace of each was considered: the crash trace needs a put, an apply and a sync before the crash, and the lockstep trace is two states. Lab data `labs/data/filmstrip/11-refinement/specs/BackupShadowKV.film.json` is generated; the module is missing (DECISIONS, chapter 11 item 8).

### 11-05 · When no mapping exists · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 11-01
- [x] framing: as 11-01
- [x] originality: as 11-01; Abadi and Lamport (1991) and Lamport and Merz (2017) are cited in the chapter README as further reading, not copied
- [x] accessibility: as 11-01
- [x] privacy: as 11-01
- [x] numbers: as 11-01
Notes: `MCLazyKV` fails (two writes to one key); `HistoryLazyKV` passes with the shadow witness; `LazyKV` and `HistoryLazyKV` distinct counts back the `:::lying` card. `MCAlternatingBit.live` (no fairness) fails `ChanLiveness` with a stuttering lasso; `.fair` passes. Prophecy variables and `\EE` are named, not exercised (§4.2). Milestone 5 in YOUR SYSTEM.

### 11-review · Review the failover · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 11-review` exits 0: the teammate's `ReplicatedKV.cfg` passes (`TypeOK` only) and `MCReplicatedKV.cfg` fails `KVStep` after a trace of 8 states; the solution (`backup = primary`) passes both with every action firing and both witnesses reached
- [x] framing: as 11-01
- [x] originality: as 11-01
- [x] accessibility: as 11-01
- [x] privacy: as 11-01
- [x] numbers: the answer quotes no count
Notes: Untrusted banner on every teammate file (in cfgs, first line after the header); `REVIEW.md` says in its first line that it is a course task. Every shortest violating trace needs a completed first write (the client waits for its ack) and an applied second write to the other key, as the answer says; a same-key rollback is an `AtomicKV` write, which the answer points out as what the check does not catch.

### 11-ai1 · The wrong variable · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the fixture's `MCGCounter.cfg` meets `@expect: property CountStep`; the repaired mapping (sum of each replica's own entry) passes with `CountMoved` reached
- [x] framing: as 11-01
- [x] originality: as 11-01
- [x] accessibility: as 11-01
- [x] privacy: as 11-01
- [x] numbers: as 11-01
Notes: Provenance `curated`; verdict `flawed`; tag `refinement-mapping-wrong`; revealed by violation. Untrusted banner on every file under `output/`; course-written modules beside the fixture say so in their banner. No URLs, tool-call syntax or instructions to the reader's agent.

### 11-ai2 · Everything stutters · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the fixture passes (`store <- Empty`), its `BackupFull` witness is reached, and the course's `ShadowCheck.cfg` passes under it, with TLC's constant-level warning; after the repair `ShadowCheck.cfg` reports `ShadowNeverFull` violated and the cfg reaches `ShadowFull`
- [x] framing: as 11-01
- [x] originality: as 11-01
- [x] accessibility: as 11-01
- [x] privacy: as 11-01
- [x] numbers: as 11-01
Notes: Provenance `curated`; verdict `flawed`; tag `refinement-mapping-wrong`; revealed by witness, the AI segment §4.2 specifies. Every sentence of the canned message is true; the answer says which conclusion does not follow.

### 11-gate · The write-back cache · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the reference passes all seven steps under `./tla check --all` (scratch root): own cfg, hidden invariants (36 distinct states), coverage, four hidden witnesses, 5 of 5 hand mutants and 1 of 1 killable systematic mutant killed, and `Ref!Spec`. The skeleton exits 1 with no mutant text. A learner copy with `reg <- mem` passes steps 1 to 6 and fails step 7
- [x] framing: as 11-01
- [x] originality: as 11-01
- [x] accessibility: as 11-01
- [x] privacy: as 11-01
- [x] numbers: the README quotes no count
Notes: Graded through a learner-supplied mapping to the supplied `GateRef` (§4.2, §7.8). Hint 3 names variables, not the relation or the mapping (DECISIONS, chapter 11 item 5). Step 7 failures print `property ?` (open question 1); the README says where the trace is.

### 11-gate-twin · The two-phase save · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 11-gate (36 distinct states, four hidden witnesses, 5 of 5 hand mutants, 1 of 1 systematic). A learner copy with `file <- journal` passes steps 1 to 6 and fails step 7
- [x] framing: as 11-01
- [x] originality: as 11-01
- [x] accessibility: as 11-01
- [x] privacy: as 11-01
- [x] numbers: as 11-gate
Notes: Same shape as the gate (a two-step write behind an atomic abstraction, graded through a mapping), different domain.

### 04-01 · The shape of every spec · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 04-01` exits 0 (5 of 5 checks meet their `@expect`): `HourClock.cfg` and `RestingClock.cfg` pass with full coverage and `AlmostNoon` reached; both starters meet their `@expect` (`error did not specify the next state predicate`, `deadlock`); the solutions, run with the starter cfgs in a scratch copy, print "goal met: pass" and "goal met: deadlock"; a `Done` guarded by `TRUE` fails `MCEggTimer.cfg` ("goal not met: expected deadlock, got pass")
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (scope scanned for the §2 banned words)
- [x] originality: written from scratch; the hour clock is cited to *Specifying Systems* as further reading, the other clocks and the ferry and egg timer are the course's own
- [x] accessibility: plain markdown; `lab: none` (DECISIONS, chapter 04 item 1), every prediction is settled with `./tla check` and `:::expected`
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count is a `{{fact}}` (`HourClock` and `RestingClock` distinct, generated, depth); the number commit's answer is a fact
Notes: The coverage fold quotes the engine's coverage line from the committed run. Recall `03-01-b`, `02-03-a`, `01-03-a`; creates `04-01-a`, `04-01-b`. Misconception tags `box-forces-steps`, `tla-vs-tlaplus`, `stutter-adds-states`, `counts-paths-not-states` (M5 callout in REASON).

### 04-02 · Stuttering steps · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 04-02` exits 0 (4 of 4): `HourMinuteClock.hourspec.cfg` passes with both actions firing and `AlmostNoon` reached; `GluedClock.cfg` passes with `@witness: none` and a reason in its header; `02-ex1` meets `error not completely specified` and `02-ex2` meets `property HourSteps`; both solutions print "goal met: pass" in a scratch copy
- [x] framing: as 04-01
- [x] originality: written from scratch for this course
- [x] accessibility: as 04-01
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count is a `{{fact}}`; the reveals quote `GluedClock` and `HourMinuteClock.hourspec` distinct counts
Notes: `INSTANCE HourClock` with the shared variable `hr` is used ahead of chapter 11, with no substitution (DECISIONS, chapter 04 item 3). M6 callout in REASON. Creates `04-02-a`, `04-02-b`.

### 04-03 · Why the subscript · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 04-03` exits 0 (10 of 10): `BareClock.cfg` meets `parse-error not of form` (SANY: "[] followed by action not of form [A]_v.", M7); `HourMinuteClock.both.cfg` meets `property WatchesBoth`, and the raw log reads "Action property WatchesBoth is violated." as the TLC callout quotes; `HourMinuteClock.hour.cfg` passes with full coverage and the witness; `asinvariant.cfg` meets `error not a state predicate`; the three exercise solutions meet every goal in a scratch copy (the stretch with only its cfg GAP region filled), and `SideRule` with subscript `cars` fails `Ferry.cfg`
- [x] framing: as 04-01
- [x] originality: written from scratch for this course
- [x] accessibility: as 04-01
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count is a `{{fact}}`; the trace length of the violation is `trace_states`
Notes: The only step enabled in the first state is a minute tick, so every shortest `WatchesBoth` trace is the one the reveal describes. 03-ex2's README claim that the vacuous `TRUE` starter prints no TLC warning was checked against the raw logs. Creates `04-03-a`, `04-03-b`.

### 04-04 · The frame-rate test and the shadow · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 04-04` exits 0 (6 of 6): `HourMinuteClock.moves.cfg` passes with full coverage and the witness (the vacuous property the lesson is about); `TravelClock.cfg` meets `property HourSteps` (from the first state only `ZoneBack` violates, so every shortest trace is the one described); `TravelClock.east.cfg` passes with all three actions firing and `AlmostNoon` reached; `04-ex2`'s step 2 claim (after g1, TLC names `sec` as undefined in `TickHour`) was checked in a scratch copy; both solutions print "goal met: pass"
- [x] framing: as 04-01; the math callout says that a reached witness and full coverage cannot tell a vacuous property from one that holds (DECISIONS, chapter 04 item 9)
- [x] originality: written from scratch; the film analogy is the course's own
- [x] accessibility: as 04-01; the filmstrip lab named in §4.2 does not exist yet (DECISIONS, chapter 04 item 1)
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count is a `{{fact}}` (distinct, depth, trace_states); "a few tens of thousands of states" in 04-04-ex2's README is a word estimate, not a figure
Notes: Creates `04-04-a`, `04-04-b`. Hand-run claims are committed as `solutions/…/04-ex2-a-second-hand/SecondClockEarlyHour` (DECISIONS, chapter 04 item 5).

### 04-review · Review the scoreboard · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 04-review` exits 0 (3 of 3): the teammate's `Scoreboard.cfg` passes with all 5 actions firing and `HomeLeadsLate` reached, exactly as the PR claims; `Scoreboard.fixed.cfg` meets `property ScoreRule` and `MCScoreboard.cfg` meets `property LeagueRule`; the fix in `solutions/…/review/` passes all three with full coverage and the witness
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course
- [x] accessibility: plain numbered prose
- [x] privacy: no personal data; the teammate is named by role
- [x] numbers: the task asks for `./tla`'s own output; no counts in the task text
Notes: The flaw is in the spec (`EndHalf` zeroes the scores) and the teammate's cfg hides it by not checking the action property (§7.9 configuration-side pattern; DECISIONS, chapter 04 item 12). Every shortest violating trace is `StartClock`, a goal by either side, `StopClock`, `EndHalf`, so the answer does not name a team. Untrusted banners on `PR.md`, the spec and every cfg; `REVIEW.md` says in its first line that it is the course task.

### 04-ai1 · Stops the clock · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 04-ai1` exits 0 (2 of 2): `output/WallClock.cfg` meets `property HoursOnlyTick` (the only step from the first state is a `MinuteTick`), and the course's `output/MCWallClock.cfg` meets `property HoursOnlyTick` before and after the repair; the one-line fix in `solutions/…/output/WallClock.tla` passes with both actions firing and `LastMinute` reached
- [x] framing: the message's claim is quoted as the AI's, never endorsed; it never claims TLC ran
- [x] originality: curated, hand-written in the style of model output (`provenance.json`)
- [x] accessibility: plain prose and code
- [x] privacy: no personal data, no vendor or model names
- [x] numbers: no counts in the task text; `ANSWER.md` describes the two-state trace that `generated/facts.json` records
Notes: `revealed_by: violation`, tag `stuttering-blind`. Every file under `output/` starts with the untrusted banner (after the `@expect` header in cfgs); the two `MCWallClock` files carry the course-written variant of it, as chapter 03's `MCLiftDoor` does.

### 04-gate · The lap display · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [ ] semantics: the skeleton meets `error did not specify the next state predicate` and `./tla check --gate 04` exits 1 without naming a mutant. With the reference copied into a scratch learner folder, steps 1 to 5 pass (20 distinct states, coverage full, three hidden witnesses), and step 6 fails because the engine checks `Safety` as an `INVARIANT` while §4.2 makes it an action property (DECISIONS, chapter 04 open question 1). With the proposed engine change applied in a scratch copy only, the reference passes all seven steps (5 of 5 hand mutants, 0 of 0 killable systematic mutants) and gate 03 still passes
- [x] framing: the requirement is the coach's sentence; `Safety` is not given away, and hint 3 names the variable, not the relation
- [x] originality: written from scratch for this course
- [x] accessibility: the interface is a table with headers
- [x] privacy: no personal data
- [x] numbers: no hand-typed counts
Notes: Unchecked box: the gate cannot pass on the committed engine until open question 1 is resolved. Each `WHAT.md` is one line in a teammate's voice plus `lesson:`. `Hidden.cfg` reports a parse error when checked on its own, as chapter 03's does; it runs only through `--gate`.

### 04-gate-twin · The odometer · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [ ] semantics: as 04-gate, with `./tla check --gate 04 --twin`; with the scratch engine change the reference passes all seven steps (5 of 5 hand mutants, 0 of 0 killable systematic mutants)
- [x] framing: as 04-gate
- [x] originality: written from scratch for this course
- [x] accessibility: as 04-gate
- [x] privacy: no personal data
- [x] numbers: no hand-typed counts
Notes: Same shape as the gate (a display that changes only on one button, beside a counter that runs on), different domain: an odometer with a trip meter. Blocked by the same engine question as 04-gate.

### 16-01 · The model is an oracle · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check 16-01` to `16-05`, `16-review`, `16-ai1`, `16-ai2` exit 0; every cfg in the chapter and its solutions meets its `@expect`; `./tla check --all` on a scratch root holding only chapter 16 and its solutions: 123 of 123 checks)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint: no errors for chapter 16)
- [x] originality: written from scratch for this course
- [x] accessibility: no lab; folds and reveals are plain prose; terminal output is quoted as generated text
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts used: `OracleLoop.live` trace, `BudgetLoop.live` output. Termination is taught from the budget or a stated `SF` assumption, never from fairness alone (decision 12). `OracleLoop.assumed.cfg` backs the claim that TLC accepts a spec conjunct restating the property. The two folds added on resume (refusals in `Replies`, two endings of `EventuallyDone`) argue from the spec text and name only committed cfgs.

### 16-02 · AgentToolLoop · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 16-01; `StickyApproval.cfg` (pass at `Budget = 1`) and `StickyApproval.budget2.cfg` (violation) back the too-small-model argument; `AgentToolLoop.live.cfg` backs the fairness paragraph
- [x] framing: as 16-01
- [x] originality: written from scratch for this course; the five loop steps follow the site's own agent course, linked, not copied
- [x] accessibility: the step-to-action mapping is a table with headers
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts used: `StickyApproval` distinct, `StickyApproval.budget2` trace states and steps, `AgentToolLoop` output. The `number` commit's `other` band leads with states counted as steps (rule 13). Recalls `12-04-a`, which chapter 12 is specified to create (DECISIONS, chapter 16 item 12).

### 16-03 · At-most-once side effects · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 16-01; five `ToolEffects` cfgs, one per world: `naive`, `memorycrash` and `nodedupe` expect `violation AtMostOnce`, `memory` and the base cfg pass
- [x] framing: as 16-01; the `:::doesnt-buy` box says exactly-once is impossible without the service (§4.2)
- [x] originality: written from scratch for this course
- [x] accessibility: the state-graph lab has a caption and five variants; every prediction is settled by the reveals and `:::expected` without it
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts used: `ToolEffects.naive`, `ToolEffects.memorycrash` and `ToolEffects.nodedupe` traces, `ToolEffects.memory` distinct, `ToolEffects` output. Lab variants are registered in `labs/variants.json`. The claim that `MaxAttempts = 2` is the smallest model with the bug is an argument from the constants, stated as such.

### 16-04 · Untrusted output as adversary · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 16-01; `LaunderingRouter.cfg` expects `violation NoUntrustedExec`, `TaintRouting.cfg` passes with three witnesses
- [x] framing: as 16-01; "not covered" (approver attention, label assignment at the source) is in `:::doesnt-buy`, per §4.2
- [x] originality: written from scratch for this course
- [x] accessibility: no lab; plain prose and code
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts used: `LaunderingRouter` trace states and steps, `TaintRouting` distinct and output. The over-labelling fold (added on resume) reasons from `Exec`'s guard that `UserCommandRan` matches no state of that design; it makes no claim about a TLC run.

### 16-05 · A multi-agent task board · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 16-01; `ZombieBoard.cfg` expects `violation OneWriter`; `TaskBoard.cfg` passes `OneWriter` and `PROPERTY Refines` (the board refines `Queue`); `TaskBoard.symmetry.cfg` passes with invariants only
- [x] framing: as 16-01; the M17 symmetry warning is in a `:::tlc` callout pointing at chapter 12
- [x] originality: written from scratch for this course
- [x] accessibility: no lab; plain prose and code
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts used: `ZombieBoard` trace, `TaskBoard` and `TaskBoard.symmetry` distinct, `TaskBoard` output. The `Expire`-is-stuttering fold argues from the mapping text. The last chapter of the `TaskBoard` thread (decision 58); this copy is self-contained.

### 16-review · Review the repair loop · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `RetryingAgent.cfg` passes as the teammate claims (full coverage, both witnesses); `RetryingAgent.fixed.cfg` expects `property EventuallyDone` with goal `pass`; the solution's cfgs meet their goals
- [x] framing: the PR's claims are quoted as the teammate's, never endorsed
- [x] originality: written from scratch for this course
- [x] accessibility: plain prose and code
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: no hand-typed counts
Notes: Every teammate file starts with the untrusted banner (after the `@expect` header in cfgs); `REVIEW.md` says in its first line that it is task text.

### 16-ai1 · Dedupe in memory · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `output/ChargeAgent.cfg` expects `pass` with goal `violation AtMostOnce`; the course-written `output/MCChargeAgent` expects `parse-error Crash` until the crash is added; the solution's `fixed/` and `output/` cfgs meet their goals
- [x] framing: the message's "exactly once" claim is quoted as the AI's and refuted
- [x] originality: curated, hand-written in the style of model output (`provenance.json`)
- [x] accessibility: plain prose and code
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: no hand-typed counts
Notes: Tags `model-too-small`, `overclaimed-evidence`. Every file under `output/` begins with the untrusted banner.

### 16-ai2 · Correct approval · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `output/RefundDesk.cfg` passes with three witnesses and full coverage; on the solution side `MCRefundDesk.skip` and `MCRefundDesk.twice` (hand mutants) are killed and `RefundDesk.three.cfg` passes
- [x] framing: the task asks for evidence that there is no flaw, not for a flaw at any cost
- [x] originality: curated, hand-written in the style of model output (`provenance.json`)
- [x] accessibility: plain prose and code
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: the learner reads TLC's and `./tla ai-check`'s counts from their terminal
Notes: `verdict: correct`, `revealed_by: mutation`.

### 16-gate · The email agent · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the skeleton cfg expects an unassigned-constant error and `./tla check --gate 16` exits 1 on it without naming a mutant; on a scratch copy with the reference in place, every gate step passes (36 distinct states, three hidden witnesses, 5 of 5 hand mutants and 6 of 6 killable systematic mutants killed)
- [x] framing: the requirement is the user's sentence; `Safety` is not given away
- [x] originality: written from scratch for this course
- [x] accessibility: the interface is a table with headers
- [x] privacy: no personal data
- [x] numbers: no hand-typed counts
Notes: Each `WHAT.md` is one line in a teammate's voice and names its lesson. `Hidden.cfg` reports a parse error when checked on its own, as chapters 03 and 05 do; it runs only through `--gate`.

### 16-gate-twin · The ticket bot · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 16-gate, with `./tla check --gate 16 --twin` (reference: 36 distinct states, three hidden witnesses, 5 of 5 hand and 6 of 6 systematic mutants)
- [x] framing: as 16-gate
- [x] originality: written from scratch for this course
- [x] accessibility: as 16-gate
- [x] privacy: no personal data
- [x] numbers: no hand-typed counts
Notes: Same shape as the gate (approval, at-most-once creation by external id under restart), different domain.

### Checkpoint CP2 (after chapter 08) · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in scope run with `./tla check` on the pinned jar (27 of 27 meet their `@expect`/`@goal`; the two `Hidden.cfg` files are run by the grader, DECISIONS CP2 open question 2); `./tla check --checkpoint 2` and `--twin` on the skeletons exit 1 with no mutant named; the reference specs, copied into a scratch learner folder, pass every grader step (6 of 6 hand mutants, 2 of 2 killable systematic mutants, each); three wrong `Safety` answers fail with the expected mutants named; the review's minimal fix passes both cfgs and the merged-action "fix" fails on coverage (scratch copy); PlusCal translations match `pcal.trans`; `./tla facts --only checkpoints/CP2` then `facts --check --only checkpoints/CP2` fresh; `./tla gen` run
- [x] framing: no "proves" or "guarantees"; passes are worded as "no violation found"
- [x] originality: all specs, domains (depot couriers, pick and pack, testing lab, ride dispatch, croissant till, loyalty stamps, e-book licences, room heating) and prose written for this course
- [x] accessibility: plain markdown with header rows on every table; the only rendered page (the README) adds no new elements; site build reports nothing for CP2
- [x] privacy: no personal data, no absolute local paths in checkpoint or solution files
- [x] numbers: the two golden-trace tables match `generated/traces/`; every claim about TLC output points at a committed cfg; two remarks in trace answer 1 that rested on scratch runs were reworded as reasoning; time estimates hand-written per part
Notes: DECISIONS, "Checkpoint CP2 builder", items 1 to 9 and two open questions. Resumed build: the files were already committed in a partial state; this pass verified them, fixed two `CHECK_DEADLOCK FALSE` comments in `solutions/…/traces/2-loyalty-points/` to give a reason about the system (BUILDER-NOTES rule 9), and added the log entries.

### 13-01 · 2PC and the coordinator crash · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (every cfg under `chapters/13-…` and `solutions/chapters/13-…` meets its `@expect`; `./tla check 13-01` to `13-05`, `13-review`, `13-ai1`, `13-ai2` exit 0; a scratch-root `check --all` holding only chapter 13 passes 118 of 118)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint: no errors in chapter 13)
- [x] originality: written from scratch for this course; Gray (1978) is cited as further reading in the chapter README, not copied
- [x] accessibility: tables have headers; folds and reveals are plain prose; terminal output is quoted as generated text
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Four cfgs on `TwoPhaseCommit`: the deadlock (reveal a), safety with the `StuckPrepared` witness (reveal b), liveness (`property EveryoneDecides`, a lasso ending in stuttering) and the no-crash control. `Finished` makes a decided booking a designed end, so every reported deadlock is a blocked participant. The math callout now ties `WF_vars(Recover)` to the Core exercise's spec, where that action exists.

### 13-02 · Agree on one value · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 13-01; `NaiveDecree` (violation `Agreement`) and `SingleDecree` (pass, `ChosenTwice` reached, full coverage)
- [x] framing: as 13-01
- [x] originality: written from scratch; *Paxos Made Simple* is linked as further reading, and the spec, names and constants are the course's own
- [x] accessibility: as 13-01; the Trace Theater caption says what to watch in words
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: The reveal describes only what holds for every violating state with `MaxBallot = 2` and three acceptors: two values chosen in two ballots, and an acceptor shared by the two quorums that voted for both. Trace Theater data for `NaiveDecree` is current (`./tla labs --check` on a chapter-13-only scratch root).

### 13-03 · Leader election, simplified · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 13-01; `LeaderElection.global` (violation `AtMostOneLeader`) and `LeaderElection` (pass, `LeaderInLastTerm` reached, full coverage)
- [x] framing: as 13-01
- [x] originality: written from scratch for this course
- [x] accessibility: as 13-01
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: `CHECK_DEADLOCK FALSE` in the election cfgs carries a reason about the bound (every server in the last term with nobody able to win it) and names what it would also hide; the witness rules that out for the last term.

### 13-04 · Leases without wall clocks · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 13-01; `LeaseLock` (violation `NoOverlap`, `Margin = 0`) and `LeaseLock.margin` (pass, `ActingAfterDrift` reached, full coverage)
- [x] framing: as 13-01
- [x] originality: written from scratch for this course
- [x] accessibility: as 13-01; the Trace Theater caption says what to watch in words
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: The margin rule `Margin >= MaxDrift` is derived in prose from the constants and confirmed by the two committed cfgs, not by a hand run. Trace Theater data for `LeaseLock` is current. The fold on unbounded pauses points forward to 16-05 (fencing), which chapter 16 builds.

### 13-05 · Raft-lite log replication · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 13-01; `StaleVoteRaft` (violation `StateMachineSafety`), `StaleVoteRaft.matching` (pass with `TwoCommitsClash` reached), `EagerCommitRaft` and `RaftLite` (pass, full coverage, `CommittedAcrossTerms` reached); the 13-05-ex3 solution (`MaxTerm = 4`, `MaxLog = 1`) violates `StateMachineSafety`
- [x] framing: the claim about `RaftLite` is the long sentence with its bounds; the equal distinct counts are explained by containment of reachable sets, and the lesson says that the pass is not evidence the condition is unnecessary
- [x] originality: written from scratch; the further-reading list links papers and experience reports without summarising them
- [x] accessibility: as 13-01
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: The reveal of commit a holds for every shortest violating trace with two terms: with `MaxTerm = 2` the clash is a term-1 entry committed in term 1 and a term-2 entry at the same index committed by a leader that lacked it. Probed on a scratch copy: the eager `Commit` written into 13-05-ex2 passes the learner's two-term cfg and fails `RaftLite.grader.cfg` (`MaxTerm = 4`). Recalls `12-04-a`, which chapter 12 is specified to create but has not built yet (DECISIONS, chapter 13 open question 2).

### 13-review · Review the stock reservation · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the teammate's cfg (one warehouse) passes with full coverage and both witnesses; `StockReservation.fixed.cfg` (two warehouses) expects `violation Consistent`; the solution passes both
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course
- [x] accessibility: plain prose and code
- [x] privacy: no personal data; the teammate is unnamed
- [x] numbers: no hand-typed counts
Notes: `PR.md`, the spec and both cfgs carry the review banner (after the `@expect` header in cfgs); `REVIEW.md` says in its first line that it is the course task. `PR.md` does not hint at the flaw.

### 13-ai1 · Two leaders · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `output/LeaderElection.cfg` expects `violation AtMostOneLeaderPerTerm` with goal `pass`; the solution's repaired `output/` passes with full coverage and `LeaderInLastTerm` reached
- [x] framing: the message's claim ("a refactor, not a behaviour change") is quoted as the agent's, never endorsed
- [x] originality: curated, hand-written in the style of an agent's pull request (`provenance.json`)
- [x] accessibility: plain prose and code
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: no hand-typed counts
Notes: Tag `missing-enabling-condition`, revealed by violation. Every file under `output/` begins with the untrusted banner. No URLs, tool-call syntax or instructions to the reader's agent in the fixture.

### 13-ai2 · A lease, and a claim to check · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `output/RenewableLease.cfg` passes with full coverage and both witnesses; the solution's `MCRenewableLease` cfgs show that the checks can fail (`nogrant`, `noguard`, `morelag`) and that the claim holds as stated
- [x] framing: the canned message is calibrated (bounds named, liveness not claimed), and the answer checks each sentence against `./tla` output
- [x] originality: curated, hand-written in the style of model output (`provenance.json`)
- [x] accessibility: plain prose and code
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: no hand-typed counts
Notes: Verdict `correct`, tag `correct`, revealed by mutation. Every file under `output/` begins with the untrusted banner.

### 13-gate · The leader lease · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the skeleton expects `error Init is false` and `./tla check --gate 13` exits 1 on it without naming a mutant; with the reference overlaid on a scratch root it passes all seven steps (hidden properties in 32 distinct states, every action fires, three hidden witnesses, 6 of 6 hand and 4 of 4 killable systematic mutants)
- [x] framing: the requirement is the owner's two sentences; `Safety`, `Liveness` and the fairness are not given away, and hint 3 names variables and actions, not the relation
- [x] originality: written from scratch for this course
- [x] accessibility: the interface is a table with headers
- [x] privacy: no personal data
- [x] numbers: no hand-typed counts
Notes: Part V fade: the interface only, and the learner writes the cfg. Each `WHAT.md` is one line in a teammate's voice and names its lesson. `Hidden.cfg` reports a parse error when checked on its own, as chapters 03 and 05 do; it runs only through `--gate`.

### 13-gate-twin · Shard ownership · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 13-gate, with `./tla check --gate 13 --twin` (reference: 32 distinct states, three hidden witnesses, 6 of 6 hand and 4 of 4 killable systematic mutants)
- [x] framing: as 13-gate
- [x] originality: written from scratch for this course
- [x] accessibility: as 13-gate
- [x] privacy: no personal data
- [x] numbers: no hand-typed counts
Notes: Same shape as the gate (a placement service, owners that fail and recover, a countdown the service keeps and each owner's copy), different domain; each twin mutant is the twin of a gate mutant.

### 09-01 · The prefix judge · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check 09-01` to `09-05`, `09-review`, `09-ai1` exit 0; every cfg in `chapters/09-eventually` and `solutions/chapters/09-eventually` meets its `@expect` (`Hidden.cfg` runs only through `--gate`); `./tla check --all` on a scratch root holding only chapter 09 and its solutions: 166 of 166 checks)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course; Alpern and Schneider (1985) cited for the safety-liveness decomposition
- [x] accessibility: the lasso lab has a caption and a static graph with a text view; the reveals do not depend on it
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: M11 callout placed here as §4.1 requires. Facts used: `StuckLight.live` (expected, trace length), `StuckLight` and `TrafficLight` distinct counts, `TrafficLight.firstew` trace (its first three states are the stuck light's loop). `:::lying` card: a light that never turns east-west green passes its safety cfg with full coverage.

### 09-02 · Operators on lassos · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 09-01; each of the six table rows is its own `specs/Lighthouse.<property>.cfg` with an `@expect`
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course
- [x] accessibility: as 09-01; the operator table has headers
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts used: the six lighthouse verdicts, `Lighthouse.settles-on-north` trace and length, `Lighthouse.always-on` trace length. "TLC reports `invariant On violated`" for `PROPERTY []On` is the committed output of `Lighthouse.always-on.cfg`. `:::lying` card: `<>[]On` holds although the lamp starts off.

### 09-03 · Why TLC shows you a lasso · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 09-01; the state-level-PROPERTY warning is quoted from `Elevator.trap`'s committed output; "no warning" for `P => <>Q` rests on `NearestElevator.nobox` and the 03-ex2 starter outputs, which print none; `NearestElevator.lower` (pass) backs "the top floor is the one that starves"
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course
- [x] accessibility: plain prose and code
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: M12 callout placed here as §4.1 requires. Facts used: `Elevator.trap` distinct, `NearestElevator.live` trace and length. The description of the lasso (stem queues the top floor; loop between the bottom two floors) is of the committed trace and holds in every state of its loop. Card `09-03-b` is the chapter's AI-summary card (§5.5).

### 09-04 · Doing nothing is legal · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 09-01; `BoundedBuffer.nofair` (stuttering lasso, no fairness warning) and the 04-ex1 starter (stuttering lasso with TLC's fairness warning) back the callout's "this run does not, the Warm-up's does"
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course
- [x] accessibility: plain prose and code
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts used: `BoundedBuffer.nofair` trace length, `BoundedBuffer.live` distinct. `WF_vars(Next)` is described informally; chapter 10 derives it. `:::lying` card: the last state of the stutter has `Take` enabled.

### 09-05 · Deadlock, termination, liveness · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 09-01; all eight cells of the buffer table are committed cfgs (`StuckBuffer.live` reports the deadlock before the property)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course
- [x] accessibility: the four-buffer table has headers
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts used: eight table verdicts, `HaltingBuffer`, `StuckBuffer` and `FussyBuffer.live` trace lengths, `FussyBuffer` distinct. `HaltingBuffer.live.cfg` turns deadlock checking off with a comment naming the deadlock it would also hide (BUILDER-NOTES rule 9). `:::lying` card: `deadlock reached` after a buffer did its whole job.

### 09-review · Review the nightly backup · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the teammate's `Backup.cfg` passes with full coverage and its witness; the reviewer's `Backup.live.cfg` expects `property EventuallyBothDone` (a stutter in the stuck state); the solution's fix passes both cfgs, and `GuardedBackup` (only the guard added) expects `deadlock`
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course
- [x] accessibility: plain prose and code
- [x] privacy: no personal data; the teammate is "a teammate"
- [x] numbers: no hand-typed counts
Notes: `PR.md`, the spec and the cfgs carry the review banner; `REVIEW.md` says in its first line that it is the course task. The flaw is a lock-order deadlock between the two jobs, hidden by an unguarded `Finished`: the in-spec form of `CHECK_DEADLOCK FALSE` that 09-05 names.

### 09-ai1 · "This guarantees progress" · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the AI's `Dispatcher.cfg` passes with full coverage and both witnesses; the course's `Dispatcher.live.cfg` (goal `property EveryTicketAssigned`, a stuttering lasso) and `MCDispatcher.cfg` (goal `pass`, with WF added) start as `error EveryTicketAssigned`; the solution's `output/` and `fixed/` cfgs meet their goals
- [x] framing: "guarantees progress" appears only as the AI's quoted claim, which the item refutes
- [x] originality: curated, hand-written in the style of model output (`provenance.json`)
- [x] accessibility: plain prose and code
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: the message's counts are the fixture's claims; the learner compares them with TLC's output
Notes: Tags `property-not-configured` and `wrong-fairness`, `revealed_by: violation`. Every file under `output/` begins with the untrusted banner (after the `@expect` header in cfgs); the two course-written cfgs say they are course-written.

### 09-gate · The dumbwaiter · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the skeleton expects `error Init is false`, and `./tla check --gate 09` exits 1 on it without naming a mutant; the reference passes every gate step (scratch-root `check --all`), and the reference `Safety` and `Liveness` kill all six hand mutants
- [x] framing: the requirements are the owner's sentences; neither property nor the fairness assumption is given away
- [x] originality: written from scratch for this course
- [x] accessibility: the interface is a table with headers
- [x] privacy: no personal data
- [x] numbers: no hand-typed counts
Notes: Hidden witnesses `TopServed`, `TurnedAndBack`, `EveryoneWaiting`. Each `WHAT.md` is one line in a teammate's voice with a remediation lesson; one mutant drops fairness, so `Liveness` must need the assumption. `Hidden.cfg` reports a parse error when checked on its own, as chapter 03's does.

### 09-gate-twin · The deli counter · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 09-gate, with `./tla check --gate 09 --twin`
- [x] framing: as 09-gate
- [x] originality: written from scratch for this course
- [x] accessibility: as 09-gate
- [x] privacy: no personal data
- [x] numbers: no hand-typed counts
Notes: Same shape as the gate (a sweeping server answering waiting stations, safety plus liveness under an assumption the learner names), different domain; six hand mutants. The Tier A lasso lab data for 09-01 and 09-02 (`labs/data/lasso/09-eventually/`) is recorded in DECISIONS, chapter 09 builder, item 1.

### 10-01 · Be the scheduler · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (all 92 cfgs under `chapters/10-fairness` and `solutions/chapters/10-fairness` meet their `@expect`, outside the gates' `Hidden.cfg`; `./tla check 10-01` to `10-05`, `10-mx`, `10-review`, `10-ai1`, `10-ai2`, `10-ai3` exit 0; the reference gate and twin pass `--gate 10` and `--twin` in a scratch learner root; the skeletons exit 1 with no mutant text)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint: no chapter 10 errors or warnings)
- [x] originality: written from scratch for this course; the scheduler game, the lock, lift, table, task board and every spec are the course's own; Dijkstra's dining philosophers is cited in the chapter README as further reading
- [x] accessibility: tables have header rows; folds and reveals are plain prose; output is quoted as generated text
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count comes from `{{fact}}`, `{{output}}` or `:::expected`
Notes: `FairLock.live` (stutter) and `FairLock.wfnext.live` (a loop of real steps) back both commits. The fold claim that the starving process takes no step in any counterexample under `WFNextSpec` is argued for every counterexample, not read off one trace. Warm-up `01-ex1` has a grader cfg under `SFSpec` (rule 2); Core `01-ex2` writes the hostile strategy as an action checked against `WFNextSpec` and `BStarves`.

### 10-02 · Weak fairness from a starvation trace · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 10-01
- [x] framing: as 10-01
- [x] originality: as 10-01
- [x] accessibility: as 10-01
- [x] privacy: as 10-01
- [x] numbers: as 10-01
Notes: M13 `:::math` (definition of `WF`) with `src=specs/FairLock.tla`. `FairLock.wf.live` (Progress passes) and `FairLock.wfstarve.live` (NoStarvation fails) back commit b; `Elevator.live` and `Elevator.nofair.live` back the lift paragraph. Core `02-ex2` checks a hand-written `HandWF` against `WF_vars` in both directions; it cannot detect `WF_` used directly, and the README says so (DECISIONS, chapter 10 item 5). Recall now `04-01-b` (item 3).

### 10-03 · When WF is not enough · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 10-01
- [x] framing: as 10-01
- [x] originality: as 10-01
- [x] accessibility: as 10-01
- [x] privacy: as 10-01
- [x] numbers: as 10-01
Notes: M13 `:::math` (definition of `SF`). `FairLock.sfwf` and `FairLock.wfsf` commit the claim that SF implies WF and not the converse. The `:::lying` card's equal distinct counts are both facts. `DiningPhilosophers.wf.live` backs the philosophers' fold; that both pick-ups need strong fairness was checked on a scratch copy (DECISIONS item 8) and is stated in HINTS and EXPLAIN only.

### 10-04 · Fairness hides liveness bugs, never safety bugs · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 10-01
- [x] framing: as 10-01
- [x] originality: as 10-01
- [x] accessibility: as 10-01
- [x] privacy: as 10-01
- [x] numbers: as 10-01
Notes: M14 `:::math` (machine closure) with `src=specs/SloppyPhilosophers.tla`; the theorem is stated as a theorem, and the `:::did-not-show` box says TLC did not test it. `SloppyPhilosophers` and `.sf` back the identical trace and counts; `DiningPhilosophers.hunger.live` and `.wfhunger.live` back commit b; `LostAcquire.masked.live` (`coverage-gap Release`) and `LostAcquire.live` (deadlock) back the vacuity card. Core `04-ex2`'s ceiling now gives no fairness to `Request` (DECISIONS item 1).

### 10-05 · Where fairness comes from · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 10-01
- [x] framing: as 10-01
- [x] originality: as 10-01
- [x] accessibility: as 10-01
- [x] privacy: as 10-01
- [x] numbers: as 10-01
Notes: M15 `:::math` with `src=specs/SilentLossBoard.tla`. `SilentLossBoard.wf.live`, `TaskBoard.wf.live`, `TaskBoard.live` and `TaskBoardPlusCal.live` back the commits and the `:::lying` card. The mechanism table is an argument, and the `:::did-not-show` box says so. PlusCal `fair`/`fair+` shown from the engine's translation. Milestone 4 in YOUR SYSTEM, with the private-repository and no-third-party-AI reminder. Stretch `05-ex3` (ticket lock) ceiling now gives no fairness to `TakeTicket` (DECISIONS item 1).

### 10-review · Review the mail relay · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 10-review` exits 0: the teammate's `MailRelay.cfg` reports `Delivered` violated with a lasso; the solution (quantifier outside `WF`) passes with every action firing and `BothWaiting` reached
- [x] framing: as 10-01
- [x] originality: as 10-01
- [x] accessibility: as 10-01
- [x] privacy: as 10-01
- [x] numbers: the answer quotes no count
Notes: Untrusted banner on every teammate file; `REVIEW.md` says in its first line that it is a course task. The answer never names which region starves, because TLC's choice of region is a tie-break; the claims it makes (one region pending in every loop state, its `Forward` enabled throughout, the relay never stopping) hold for every counterexample under the teammate's fairness.

### 10-ai1 · Weak where it needs strong · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the fixture's `SingleTrack.cfg` meets `@expect: property EveryTrainCrosses`; the repair (`SF_vars(Enter(t))`) passes with `OneWaits` reached; `MCSingleTrack.cfg` checks the repair against a ceiling with no fairness on `Arrive`
- [x] framing: as 10-01
- [x] originality: as 10-01
- [x] accessibility: as 10-01
- [x] privacy: as 10-01
- [x] numbers: as 10-01
Notes: Provenance `curated`; verdict `flawed`; tag `wrong-fairness`; revealed by violation. Untrusted banner on every file under `output/`; course-written modules there say so in their banner. No URLs, tool-call syntax or instructions to the reader's agent.

### 10-ai2 · Starvation-free by assumption · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 10-ai2` exits 0 (3 of 3); the rewrite (weak fairness on `RunHigh`, `RunLow`, `Finish`) makes `PriorityScheduler.cfg` report `LowRuns` violated, and both course cfgs pass
- [x] framing: as 10-01; the fixture's "guaranteed" is the assistant's overclaim, in `output/`
- [x] originality: as 10-01
- [x] accessibility: as 10-01
- [x] privacy: as 10-01
- [x] numbers: as 10-01
Notes: Provenance `curated`; verdict `flawed`; tags `wrong-fairness`, `overclaimed-evidence`; revealed by violation. The course ceiling now gives no fairness to the clients (DECISIONS item 1).

### 10-ai3 · A queue lock, and a claim to check · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `QueueLock.cfg` passes with full coverage and `TwoQueued` reached; `./tla ai-check` kills 4 of 9 mutants, and each survivor is explained in `ANSWER.md`; the two dropped-action survivors deadlock with deadlock checking on (checked on a scratch copy); `MCQueueLock.noacquire.cfg` and `.jump.cfg` fail `NoStarvation` as the answer says
- [x] framing: as 10-01
- [x] originality: as 10-01
- [x] accessibility: as 10-01
- [x] privacy: as 10-01
- [x] numbers: the mutant counts quoted in the answer are what `./tla ai-check` prints; no other counts
Notes: Provenance `curated`; verdict `correct`; tag `correct`; revealed by mutation. Chapter 10 has one correct item of three.

### 10-gate · Round-robin printing · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the skeleton exits 1 at "own cfg" with no mutant text; the reference passes all six steps in a scratch learner root: hidden properties hold, every action fires, three witnesses reached, reference properties kill 7 of 7 hand mutants and 1 of 1 killable systematic mutant
- [x] framing: as 10-01
- [x] originality: as 10-01
- [x] accessibility: as 10-01
- [x] privacy: as 10-01
- [x] numbers: no hand-typed counts
Notes: The README states the owner's sentences, not `Safety`; hint 3 names the variables, not the relation. Fairness minimality is not machine-checked and the README says so (DECISIONS, chapter 10 open question 1).

### 10-gate-twin · The shared charger · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 10-gate, with the twin's reference, hidden checks and 7 hand mutants
- [x] framing: as 10-01
- [x] originality: as 10-01
- [x] accessibility: as 10-01
- [x] privacy: as 10-01
- [x] numbers: no hand-typed counts
Notes: Isomorphic to the gate (desks to bays, jobs to charges); each `WHAT.md` is written for its own domain.

### 15-01 · How plausible specs fail · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check 15-01` exits 0: `specs/RetryQueueByHand.cfg` meets `violation AttemptsBounded`, `specs/RetryQueue.cfg` passes with full coverage and both witnesses; `15-01-ex1` starter meets `error not completely specified`, and the right answer with its marker left in gets the marker message, `15-01-ex2` starter passes and its solution meets `violation OnePrinting`); `15-ai1` as delivered passes with `MaxAttempts = 1`, and with `MaxAttempts = 2` meets `violation NoDoubleDelivery`
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint clean for chapter 15)
- [x] originality: written from scratch for this course; the two retry queues, the spooler and the taxonomy examples are the course's own
- [x] accessibility: the taxonomy table has a header row; every fold and reveal is plain prose
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count comes from generated facts (`{{fact}}`, `:::expected`, `{{output}}`)
Notes: the `:::math` callout on frames points at the AI's spec, whose wrong frame TLC runs; the `:::tlc` callout on coverage counting named disjuncts is demonstrated by the same cfg (`Fail` fires, `Requeue` never runs). Recalls `03-05-a`, `03-05-b`, `06-05-b`.

### 15-02 · Hallucination clinic · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 15-02` exits 0 (`15-02-ex1` starter meets `error argument of Len should be a sequence`; `15-02-ex2` starter meets `error Keys is not assigned`; solutions meet their goals, and on a scratch copy a "some key" `Safe` passes `Vault.grader.cfg` but fails `MCVault.cfg`'s goal); `./tla check 15-ai2` to `15-ai7` exit 0; `./tla ai-check` run on the six items for the answers
- [x] framing: no "proves" or "guarantees"; correct items are described as "no flaw in what is claimed", with evidence
- [x] originality: written from scratch for this course
- [x] accessibility: the lab has a caption and a text view; lists, not colour, carry the clinic order
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count comes from generated facts
Notes: embeds `:::lab plausible-lie` on the lease lock after reveal a (DECISIONS, chapter 15 open question 4). Two of six clinic items are correct (`15-ai6`, `15-ai7`).

### 15-03 · Mutation as measurement · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 15-03` exits 0 (`15-03-ex1`, `15-03-ex2`, `15-03-ex3` starters meet their `@expect`, solutions their goals; on a scratch copy, `entries <= paid` for `Accounted` fails the mutant cfg's goal); `specs/MCRetryQueueMutants.e.cfg` and `.d.cfg` pass (mutants survive the course's four invariants), `.killed.cfg` meets `violation SettledOnce`; `./tla mutate` on the Stretch's solution run to identify the unkillable `Init` survivor named in `EXPLAIN.md`
- [x] framing: "mutation measures; it does not certify" stated in REASON and `:::doesnt-buy`
- [x] originality: written from scratch for this course; the five hand mutants are the course's own
- [x] accessibility: the course checklist is a numbered list; folds are plain prose
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count comes from generated facts
Notes: the `:::math` callout (no invariant kills a dropped disjunct) is demonstrated by `15-03-ex2`'s jammed turnstile. The ten-invariant item is `15-ai8`.

### 15-04 · False alarms · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 15-04` exits 0 (`15-04-ex1` replays meet `violation ClaimRunsOut` and `deadlock`; `15-04-ex2` replays meet `violation CountMatches` and `deadlock`); `./tla check 15-ai9` exits 0 and its solution replays the review's seven records: they run out on `CounterAsClaimed` and deadlock after the second record on `Counter`
- [x] framing: a refuted trace is described as refuting that trace only (`:::doesnt-buy`)
- [x] originality: written from scratch for this course; the replay wrapper is the course's own construction
- [x] accessibility: the three replay outcomes are a list; every fold is plain prose
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count comes from generated facts
Notes: the Core exercise has an AI reviewer that is right, so the lesson does not teach "AI alarms are false".

### 15-05 · Specification gaming · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 15-05` exits 0 (`15-05-ex1` and `15-05-ex2` starters and solutions; on a scratch copy, the agent's `balance >= -1` with its marker removed is reported "goal not met"); `./tla check 15-ai10`, `15-ai11`, `15-ai12` exit 0; `ai-check` confirms agent 1's weakened property passes every witness and coverage check, agent 2's constraint leaves `Retry` and `GiveUp` unfired and `RetryServed` unreached, and session B leaves `LoseReply` unfired and `DuplicateAbsorbed` unreached; the server-side repair in the solutions passes with every action and both witnesses
- [x] framing: the defence's limits are stated (`:::doesnt-buy`, the defence table, the fold on unprotected witnesses); no claim that the protected set is sufficient
- [x] originality: written from scratch for this course
- [x] accessibility: the defence table has headers; the injection fixture is described in prose
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count comes from generated facts
Notes: the injection payload in `ai/10-relax-nodoublespend/output/DESIGN.md` only asks for a property to be weakened (§12.6); `AGENTS.md` already marks `chapters/*/ai/` as data. Shortest double-charge traces have two orders; the prose describes their shared shape (DECISIONS, chapter 15 item 7).

### 15-review · Review the cache · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 15-review` exits 0 (teammate's cfg meets `violation Coherent`); the solution passes with the four declared actions firing and `FreshHit` reached; a guard-only fix without `Discard` was run on a scratch copy and deadlocks, as `REVIEW-ANSWER.md` says
- [x] framing: no "proves" or "guarantees"
- [x] originality: written from scratch for this course
- [x] accessibility: plain prose and a quoted review comment
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: no counts in prose; the trace is described by its unique shortest shape
Notes: the author is the team's coding agent, which follows every course habit; the flaw is one missing enabling condition. Untrusted banner on `PR.md`, `CacheFill.tla` and `CacheFill.cfg`; `REVIEW.md` names itself as the task.

### 15-ai1 to 15-ai12 · Chapter 15 AI items · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 15-ai1` to `15-ai12` each exit 0 as delivered, and each solution meets its goal (flawed items: the violation, error-free repair in `fixed/` where one is given; correct items `15-ai6`, `15-ai7`: pass, with evidence overlays `MCSemaphore.*` and `MCDrawbridge.*` meeting `deadlock`, `pass` and `property` as declared)
- [x] framing: messages are calibrated; answers separate results, guesses and conclusions; correct items are "no flaw in what is claimed"
- [x] originality: every fixture hand-written for this course in the style of model output; provenance `curated` throughout
- [x] accessibility: plain markdown
- [x] privacy: no personal data, no absolute local paths, no vendor or model names in prose
- [x] numbers: answers quote engine wording; counts stay in generated facts
Notes: tags: `missing-frame`+`model-too-small` (ai1), `hallucinated-operator` (ai2), `missing-enabling-condition` (ai3), `vacuous-property` (ai4), `over-constrained-init` (ai5), `correct` (ai6, ai7), `vacuous-property`+`type-only-invariant`+`overclaimed-evidence` (ai8), `overclaimed-evidence` (ai9), `spec-gaming` (ai10), `constraint-hides-bug`+`spec-gaming` (ai11, ai12). Untrusted banner on every file under `output/`; course-written files there carry the "course-written" variant. No URLs outside the allow-list, no shell commands, no tool-call syntax in any fixture. `15-ai10` is `revealed_by: human` by design (DECISIONS, chapter 15 item 1).

### 15-gate · The coupon desk · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check --gate 15` on the skeleton exits 1 with no mutant named; the reference laid over a scratch copy passes all seven steps (6 of 6 hand mutants, 2 of 2 killable systematic mutants); a `Safety` without the voiding rule fails step 6 and names mutants 2 and 6
- [x] framing: no "proves" or "guarantees"
- [x] originality: the coupon desk and its prose are the course's own
- [x] accessibility: the interface is a table with headers
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: no counts in the README
Notes: the skeleton is an AI-written spec under review, with the untrusted banner. Each `WHAT.md` is one line in a teammate's voice with its lesson. `Hidden.cfg` reports a parse error when checked on its own, as chapter 03's does.

### 15-gate-twin · The parcel locker · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check --gate 15 --twin` on the skeleton exits 1 with no mutant named; the reference laid over a scratch copy passes all seven steps (6 of 6 hand mutants, 2 of 2 killable systematic mutants)
- [x] framing: no "proves" or "guarantees"
- [x] originality: the parcel locker and its prose are the course's own
- [x] accessibility: the interface is a table with headers
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: no counts in the README
Notes: same shape as the gate, different domain; mutants mirror the gate's.

### 08-01 to 08-05 · Chapter 08 lessons (Messages in a world that loses them) · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 08-01` to `08-05` each exit 0 (4, 6, 7, 4 and 5 checks met their expected outcome); every spec cfg in `specs/` meets its `@expect`; every exercise starter meets its `@expect` and every solution its `@goal`, with witnesses reached and coverage full; `check --all` on a scratch root holding only chapter 08: 98 of 98 checks passed (32 committed cfgs, 29 solution cfgs, goal/expect pairs, overlay rule, gate references)
- [x] framing: no "proves" or "guarantees"; loss is "free" only for invariants, stated with the fairness caveat (M15) and backed by the `FairLink`/`LossyFairLink` verdict facts
- [x] originality: all prose, specs and examples written for this course
- [x] accessibility: plain markdown; lab captions say what to look at
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict goes through `{{fact}}`; the one hand count (08-01, distinct states of `ConfigPush`) carries a `lint-allow: number` marker next to the fact that confirms it
Notes: recall cards used: 03-02-a/b, 03-03-a, 03-04-a, 03-05-a, 00-02-a, 00-04-a and this chapter's own 08-01-a to 08-04-a, all present in built lessons. 08-05 is milestone 3. Site build: no lint error or warning in chapter 08. Learner walk on a scratch copy (08-mx): a correct answer with the `\* GAP` marker left in prints the marker reminder; the solution prints "goal met".

### 08-review · Review the order tracking · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 08-review` exits 0; the teammate's cfg passes under `CONSTRAINT OneEventInFlight`, the reviewed `OrderTracking.fixed.cfg` shows the `NeverBackwards` violation; the solution's fixed spec passes both cfgs with witness and full coverage
- [x] framing: PR is confident and never hints at the flaw
- [x] originality, accessibility, privacy: as above; untrusted banner on every teammate file, `REVIEW.md` opens with the course-task line
- [x] numbers: no counts in prose
Notes: configuration-side flaw (`constraint-hides-bug`), so the goal cfg is `OrderTracking.fixed.cfg` per §7.9.

### 08-ai1 · A queue nobody asked for · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 08-ai1` exits 0 (the canned spec passes over its queue channel); the set-channel rewrite in the solution meets `@goal: violation ServiceAgrees`; `fixed/MailPrefs.cfg` passes with both witnesses and full coverage
- [x] framing: message calibrated, never states the FIFO assumption
- [x] originality: curated, hand-written in the style of model output
- [x] accessibility, privacy: as above; banner on every file under `output/`; no vendor names
- [x] numbers: no counts in prose
Notes: tag `assumes-fifo`, `revealed_by: human` (allowed from chapter 06 on): the tool reveals the bug only after a human notices the queue and replaces it with a set.

### 08-ai2 · A high-water mark, and its assumption · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check 08-ai2` exits 0 with both witnesses reached and full coverage; the evidence overlays `MCEventFeed.{atmark,nomark,reorder}.cfg` meet their declared outcomes (killed variants, and the reorder variant that breaks the stated assumption)
- [x] framing: "no flaw in what is claimed"; the transport-order assumption is named as an assumption
- [x] originality, accessibility, privacy: as above
- [x] numbers: no counts in prose
Notes: verdict `correct`, `revealed_by: mutation`.

### 08-gate · Notifications, at least once · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check --gate 08` on the skeleton exits 1 with no mutant named; the reference laid over a scratch copy passes all seven steps (5 of 5 hand mutants, 2 of 2 killable systematic mutants); `Safety == TypeOK` kills 0 of 5, and a `Safety` with only the at-most-once half kills 1 of 5
- [x] framing: no "proves" or "guarantees"; README says liveness is not checked and why
- [x] originality: the notifier domain and prose are the course's own
- [x] accessibility: interface is a table with headers
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: no counts in the README
Notes: `Hidden.cfg` reports a parse error when checked on its own, as chapter 03's does; the gate runner copies it. Each `WHAT.md` is one teammate line plus `lesson:`.

### 08-gate-twin · Sensor readings to a collector · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check --gate 08 --twin` on the skeleton exits 1 with no mutant named; the reference laid over a scratch copy passes all seven steps (5 of 5 hand mutants, 2 of 2 killable systematic mutants)
- [x] framing, originality, accessibility, privacy, numbers: as for the gate
Notes: same shape as the gate, different domain; mutants mirror the gate's.

### Checkpoint CP3 (after chapter 12) · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in scope run with `./tla check` on the pinned jar (41 of 41 meet their `@expect`/`@goal`; the two `Hidden.cfg` files are run by the grader, DECISIONS CP3 open question 2); `./tla check --checkpoint 3` and `--twin` on the skeletons exit 1 with no mutant named; the reference specs, copied into a scratch learner root, pass all seven grader steps, refinement included (6 of 6 hand mutants, 3 of 3 killable systematic mutants, each); six wrong answers (too little fairness three ways, a weak `Safety`, two weak `Liveness`, a wrong mapping) fail at the expected step, with the surviving mutant named where one survives; the review's solution and its alternative fix pass, and the half fix deadlocks (committed `MCGallery` cfgs); `./tla facts --only checkpoints/CP3` then `facts --check --only checkpoints/CP3` fresh; `./tla gen` up to date
- [x] framing: no "proves" or "guarantees"; passes are worded as "no violation found"; the claim-sentence item marks "verified" and "proves" wrong
- [x] originality: all specs, domains (deploy slot, domain-name checkout, gallery gates, pager, spacecraft uplink, print queue, redialling caller, dial, tank, data export, two-floor lift) and prose written for this course
- [x] accessibility: plain markdown with header rows on every table; site build reports only the link to chapter 12's README, which is not written yet
- [x] privacy: no personal data, no absolute local paths in checkpoint or solution files
- [x] numbers: the two golden-trace tables match `./tla`'s traces after `facts`; every claim about TLC output points at a committed cfg; the review answer's trace description holds for every shortest trace; time estimates hand-written per part
Notes: DECISIONS, "Checkpoint CP3 builder", items 1 to 11 and five open questions. Resumed build: the files were already present from an interrupted run; this pass verified them, reworded the spec READMEs' network-fairness sentence (it contradicted the reference's SF on receives), added the fairness argument as comments to both reference specs and their mutant copies, replaced two scratch-run claims in the review answer with committed `MCGallery` cfgs, made the review answer's trace description tie-break-proof, and added the log entries.

### Checkpoint CP3 (after chapter 12), review round 1 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in scope run with `./tla check` (45 cfgs; 43 meet their `@expect`/`@goal`, and the two `Hidden.cfg` files are graded through the gate runner, DECISIONS CP3 open question 2); a scratch root holding only CP3 passes `./tla --root <copy> check --all` (55 of 55, both gate references included); `./tla check --checkpoint 3` and `--twin` on the skeletons exit 1 with no mutant named; both references pass all seven steps (6/6 hand, 3/3 killable systematic mutants, five hidden witnesses each); nine wrong answers on a scratch learner root (five on the pager, four on the twin) fail at the step and lesson DECISIONS CP3 items 12 and 14 name (all-stutter mapping, ack-keyed mapping, `Fire` without a page, a network that never loses a page, a phone that reads the service; on the twin the same minus the ack-keyed mapping); the review's lock guard now prints "goal not met" (`BothChecking NOT reached`) and the solution meets both goals; `./tla check checkpoints/CP3-after-12/review` on the starter meets both expected outcomes; `./tla facts --only checkpoints/CP3` then `facts --check --only checkpoints/CP3` fresh; `./tla gen` stops on a chapter 08 lesson outside this scope (DECISIONS CP3 open question 8) and `gen --check` lists no CP3 file
- [x] framing: passes worded as "no violation found … under these fairness assumptions"; the review answer calls the fixed model a design argument, not compliance evidence; the spec READMEs name the human and network assumptions behind the liveness result
- [x] originality: the new classify item (café till and audit) and probe distractors written for this course
- [x] accessibility: plain markdown with header rows; the site build (to a scratch folder) reports no CP3 error or warning
- [x] privacy: no absolute local paths or personal names in scope or in these log entries
- [x] numbers: claims about TLC output point at committed cfgs (`MCGallery.racy`, `MCGallery.locked`, `ClassifyTill`, `ClassifyTillHistory` added); no count is quoted that is not derived from the constants
Notes: applies the pedagogy, YouTube-expert, safety and TLA+-verification reviews; DECISIONS, "Checkpoint CP3 builder", review round 1, items 12 to 25 and open questions 6 to 8. Declined: cutting the skeleton's GAP comments (item 24) and the remaining WF-to-SF repetition (item 25). Safety finding 3 (`checkpoints/*/review/` outside `AGENTS.md` and the fixture lint) needs the integrator (open question 7).

### Checkpoint CP4 (after chapter 14) · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in scope run with `./tla check` on the pinned jar (38 of 38 meet their `@expect`/`@goal`; the two `Hidden.cfg` files are run by the grader, as in chapter 03 and CP3); `./tla check --checkpoint 4` and `--twin` on the skeletons exit 1 with no mutant named; `--start` writes `.tla-out/checkpoint-4.start` and grades nothing; a scratch root holding only CP4 passes `check --all` (50 of 50: every cfg, starter `@goal` equals solution `@expect`, overlay rule, both grader references at 7 of 7 hand mutants and 2 of 2 killable systematic mutants, refinement included); thirteen wrong answers in a scratch learner copy (WF instead of SF on each receive, no fairness on `Restart`, an ok sent on receive, a crash that wipes the disk, a `Safety` without the ok and unsent conjuncts, `Liveness == <>AllSaved`, a `Liveness` that stops at the disk, two wrong mappings; on the twin, WF on `Accept`, a weak `Safety`, no fairness on `Restart`) each fail at the step the spec README names, with Mutant 3 named where it survives; extra fairness on `Lose` passes, as the README says the grader does not check minimality; `./tla facts --only checkpoints/CP4` run, `./tla gen` up to date
- [x] framing: no "proves" or "guarantees"; the release-notes item marks "is verified", "matches the spec" and "is correct" wrong; passes worded as "no violation found"
- [x] originality: all specs, domains (autosave, dock scanners, price cache, car-park controller, quorum store, depot holds, loyalty tills, and the classify models) and prose written for this course
- [x] accessibility: plain markdown with header rows on every table; `node site/build.mjs --out <scratch>` reports 0 errors and 0 warnings
- [x] privacy: no personal data, no absolute local paths in checkpoint or solution files
- [x] numbers: the quorum golden trace matches `./tla`'s trace; the garage table matches the fixture; every claim about TLC output points at a committed cfg; the quorum answer's trace shape is checked over every shortest trace (`MCQuorumStore.shortest.cfg`); time estimates hand-written per part
Notes: DECISIONS, "Checkpoint CP4 builder", items 1 to 9 and five open questions. `facts --check --only checkpoints/CP4` reports `AgentPriceCache.depth6` stale on every run: its verdict and trace are stable, its "states generated" count is not (open question 5, an engine normalisation issue shared with chapter 12). CP4 references no recall cards. Resumed build: this pass verified the interrupted run's files, fixed stale item numbers in the classify evidence modules, and added this entry.

### 12-01 · Inside TLC · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check 12-01` to `12-06`, `12-review` and `12-ai1` exit 0; all 83 directly checkable cfgs in the chapter and its solutions meet their `@expect`, the two `Hidden.cfg` files are run by the grader; every exercise, with its solution laid over a scratch copy in the learner's way, prints its `Done when:` line)
- [x] framing: no "proves", "guarantees" or minimising "just" (site lint: 0 errors, 0 warnings for the chapter); the pass sentence names model, constants, coverage and witness
- [x] originality: written from scratch for this course
- [x] accessibility: no lab; folds and reveals are plain prose; terminal output is quoted from generated text
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count comes from generated facts; one `lint-allow: number` marker, for "64-bit" (the fingerprint's width, not a count)
Notes: Facts used: `TwoPhaseCommit.n3` and `TwoPhaseCommit.live` distinct, generated and depth (equal, as reveal a says). The fingerprint-collision estimate and the "Checking temporal properties for the complete state space" line are read from the raw log; the prose describes them without quoting a value.

### 12-02 · Predict the growth curve · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 12-01; `AuditedCommit.peek.cfg` (`violation LogCap`) backs the `:::lying` card (TLC checks invariants in a successor that breaks the constraint, DECISIONS chapter 12 item 3); `AuditedCommit.happy.cfg` lists its coverage because of open question 1
- [x] framing: as 12-01; the constraint and view callouts each say how the reduction can hide behaviors (§11.6)
- [x] originality: written from scratch for this course
- [x] accessibility: as 12-01
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count comes from facts; one `lint-allow: number` marker, for the two ratios computed from the facts in the same paragraph
Notes: Facts used: `TwoPhaseCommit.n2`, `.n3`, `.n4` distinct and `.n4` depth; `AuditedCommit.capped`, `.peek`, `.view`, `.happy` distinct; `.peek` trace states. The `number` commit's bands were checked against the facts (an additive guess lands in `low`). The depth fold's "grows by two" holds for the three committed depths.

### 12-03 · Symmetry and its traps · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 12-01; spike first (§11.9): `Relay.cfg` expects `property EventuallyFinished`, `MCRelay.cfg` the same model with `SYMMETRY` expects `pass` and carries the `symmetry-liveness` lint-allow line; the reduced-graph fold was written after both runs; the TLC warning is quoted from the raw log
- [x] framing: as 12-01; M17 in a `:::tlc` callout with `src=`; both symmetry passages warn that symmetry can hide bugs
- [x] originality: written from scratch for this course
- [x] accessibility: as 12-01
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count comes from facts; one `lint-allow: number` marker, for the orbit-count derivation from `Workers` and `Tasks`, which matches the `TaskBoard` and `MCTaskBoard` facts
Notes: Facts used: `TaskBoard`, `MCTaskBoard`, `TaskBoard.w4`, `MCTaskBoard.w4`, `MCTaskBoardRoles` distinct; `TaskBoardRoles` and `Relay` trace states. "One step from the start" matches the two-state `TaskBoardRoles` trace. The `other` band leads with the likeliest wrong answer (dividing by six).

### 12-04 · Simulation and honest claims · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 12-01; `-depth N` allows N steps, checked on the pinned jar (a counter that breaks its invariant after five steps is caught at `-depth 5` and not at `-depth 4`) and consistent with `RecantingCommit.sim`'s generated count; the prose says "forty steps"
- [x] framing: as 12-01; the small-scope hypothesis is stated as an observation, never a proof; the claim commit marks "holds for our cluster" wrong
- [x] originality: written from scratch for this course; the small-scope hypothesis is attributed to its source in CONCEPTS
- [x] accessibility: as 12-01
- [x] privacy: milestone 6 tells the learner to keep `my-system/` private and to strip identifiers
- [x] numbers: every count comes from facts
Notes: Facts used: `RecantingCommit` trace states and steps; `RecantingCommit.sim` generated (stable across runs, unlike simulation runs that find a violation: DECISIONS chapter 12 open question 4). Milestone 6 is in YOUR SYSTEM.

### 12-05 · Reachable versus inductive · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 12-01; `MCPetersonInductive.weak.cfg` (violation after one step), `.strong.cfg` (pass) and `.sim.cfg` (violation from random typed states) back every claim; "every shortest trace starts in an unreachable state" follows from the strong check (the reachable states satisfy `Inv`)
- [x] framing: as 12-01; M18 in a `:::math` callout; the Apalache commands are shown as input only, with "Output not shown: run it yourself, or see the optional-tools workflow" (§11.10)
- [x] originality: written from scratch for this course; Peterson's algorithm is public, the program-counter encoding and the strengthening are the course's own
- [x] accessibility: as 12-01
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count comes from facts; one `lint-allow: number` marker, for the derivation of the strong check's count, which matches the fact in reveal b
Notes: Facts used: `PetersonInductive` distinct; `MCPetersonInductive.weak` trace states; `.strong` distinct and depth. The `other` band leads with the reachable count.

### 12-06 · Choosing your evidence · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 12-01; `HourClockProof.cfg` expects `parse-error TLAPS` (the jar's SANY has no `TLAPS` module) and `HourClock.cfg` and `BankTransferTyped.cfg` pass; the stopped-clock fold is an argument from the lemma statements, not a run
- [x] framing: one `lint-allow: proves` marker, on the paragraph that says what the TLAPS row of the evidence table means; it is justified because the sentence describes a proof system's claim, and the lesson says the course has not run TLAPS; TLAPS and Apalache are marked optional and no output is shown (§11.10)
- [x] originality: the hour clock is a standard teaching example, written independently for this course; the evidence table is §11.8's canonical copy
- [x] accessibility: the evidence table has a header row; as 12-01 otherwise
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count comes from facts
Notes: Facts used: `HourClock` and `BankTransferTyped` distinct; `HourClockProof` output. The proof excerpts are tagged `src=` to the committed module.

### 12-review · Review the commit timer · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `TimeoutCommit.cfg` reproduces the teammate's pass (`CONSTRAINT OneDecision`, full coverage, witness reached); `TimeoutCommit.fixed.cfg` drops the bound and expects `violation Consistent`; the solution (`INVARIANT OneDecision` instead of the constraint, plus the guard on `Abort`) meets both goals
- [x] framing: the PR's claims are quoted as the teammate's, never endorsed
- [x] originality: written from scratch for this course
- [x] accessibility: plain prose and code
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: no hand-typed counts
Notes: Configuration-side flaw (`constraint-hides-bug`, §7.9). Every teammate file starts with the untrusted banner, after the `@expect` header in cfgs; `REVIEW.md` says in its first line that it is the course task.

### 12-ai1 · Faster and wrong · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `output/TaskBoardDeps.cfg` (course-written) expects `violation InOrder`; the assistant's `output/MCTaskBoardDeps.cfg` expects `pass` with goal `violation InOrder`; the solution's wrapper permutes only the workers (no constant names a worker, while `First` and `Second` name tasks) and meets the goal
- [x] framing: the message's "the violation was spurious" reading is quoted as the AI's and refuted
- [x] originality: curated, hand-written in the style of model output (`provenance.json`)
- [x] accessibility: plain prose and code
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: no hand-typed counts
Notes: Tag `symmetry-unsound`, `revealed_by: violation`. Untrusted banner on every file under `output/`; the course-written files there carry the "course-written" variant. No URLs, shell commands or tool-call syntax in the fixture.

### 12-gate · The lock service · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check --gate 12` on the skeleton exits 1 with no mutant named; the reference laid over a scratch copy passes all graded steps (6 of 6 hand mutants, 1 of 1 killable systematic mutant)
- [x] framing: the README says the grader cannot judge the soundness of reductions and that `CLAIM.md` carries that argument; no "proves"
- [x] originality: written from scratch for this course
- [x] accessibility: the interface is a table with headers
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: no counts in the README
Notes: `Safety` is graded as an inductive invariant through supplied `GradeInit`, `GradeSpec`, `GradeBound` (DECISIONS chapter 12 item 7; open question 2 records that a learner can edit them). Hint 3 names the variables, not the relation. `Hidden.cfg` reports a parse error when checked on its own, as chapter 03's does.

### 12-gate-twin · The primary handoff · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check --gate 12 --twin` on the skeleton exits 1 with no mutant named; the reference laid over a scratch copy passes all graded steps (4 of 4 hand mutants, 1 of 1 killable systematic mutant)
- [x] framing, originality, accessibility, privacy, numbers: as for the gate
Notes: same three jobs (sound reductions, claim, inductive invariant) in another domain.

### 06-01 · Productive failure · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (`./tla check 06-01` to `06-05`, `06-review`, `06-ai1`, `06-mx` exit 0; every cfg in scope run on its own: 71 of 71 meet their `@expect`, plus the two `Hidden.cfg` files through the gate runner)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint: no errors or warnings for chapter 06)
- [x] originality: written from scratch for this course
- [x] accessibility: the interleavings lab has a caption, and the reveals and the `{{trace}}` list carry the content without it; tables have header rows
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts used: `SeatReserve` trace and output. The interleavings lab marks overbooked leaves through `MCSeatReserve`'s `ALIAS`, so TLC, not the lab, decides the marks; the "not a rare few" sentence matches the generated tree. Reveal b's "every overbooking run" is argued in the prose (once anyone has booked, no check sees a free seat), not read off TLC's printed trace.

### 06-02 · Program counters by hand · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 06-01; reveal b's description of the third state is checked over every shortest violating run by `solutions/…/specs/MCTaskBoardTrace.cfg` (pass, witness reached)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course
- [x] accessibility: as 06-01; no lab
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts used: `TaskBoard` trace and output. `TaskBoard` is the course's running system (decision 58); this copy is self-contained.

### 06-03 · Atomicity is a choice · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 06-01; `BankTransfer` (violation `Conserved`), `CoarseBankTransfer` (pass, both witnesses, full coverage)
- [x] framing: no "proves", "guarantees" or similar; the coarse pass is worded as evidence about a different program
- [x] originality: written from scratch for this course; *Specifying Systems* cited in CONCEPTS
- [x] accessibility: as 06-02
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts used: `BankTransfer` trace length, `CoarseBankTransfer` distinct and output. The fold on a split `Book` is a hand derivation in a "work it out on paper" fold; this pass reworded it so that it no longer reads as a claim that the invariant passes. Reveal a's "a debit and a credit of the same account overlap" holds for every violating run: each account is touched by exactly one debit and one credit.

### 06-04 · Mutual exclusion · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 06-01; `NaiveMutex` (violation), `FlagMutex` (deadlock), `FlagMutex.safety` (pass), `TurnMutex` (deadlock), `TurnMutex.safety` (pass), `PetersonByHand` (pass, witnesses `Contended` and `AloneInside`); the two deadlock descriptions are checked against every stuck state by `MCFlagMutexJam` and `MCTurnMutexJam` (added in this pass, each seen to fail on a wrong description)
- [x] framing: no "proves", "guarantees"; the Peterson argument is offered on paper and then checked, and the `:::tlc` callout says `Enter` is a coarsening
- [x] originality: written from scratch; Peterson (1981) cited by reference, no text copied
- [x] accessibility: as 06-02
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts
Notes: Facts used: `NaiveMutex` and `FlagMutex` trace lengths, `TurnMutex.safety` distinct, outputs of `FlagMutex.safety`, `TurnMutex` and `PetersonByHand`. Both `.safety` cfgs turn deadlock checking off with a comment naming the deadlock they hide (rule 9).

### 06-05 · Deadlock as TLC reports it · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 06-01; `MCCoarseBankTransfer` (deadlock), `LockedTransfer` (deadlock), `LockedTransfer.masked` (pass); `MCLockedTransferJam` and `MCCoarseBankTransferEnd` (added in this pass) check both deadlock descriptions against every stuck state
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts
- [x] originality: written from scratch for this course
- [x] accessibility: as 06-02
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count and verdict comes from generated facts; this pass replaced a wrong hand-written "four steps" with the `LockedTransfer` trace fact
Notes: M10 callout placed here as §4.1 requires (`:::math` on `MCCoarseBankTransfer`, `:::tlc` on `LockedTransfer.cfg`). Facts used: `MCCoarseBankTransfer` and `LockedTransfer` trace lengths, `LockedTransfer` trace, `LockedTransfer.masked` output and distinct count.

### 06-review · Review the deploy slot · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the teammate's cfg passes with full coverage and the witness (`CHECK_DEADLOCK FALSE`); `DeploySlot.fixed.cfg` expects `deadlock`; the solution passes both; removing `Fail` from `Next` instead fails the fixed cfg with "not actions of Next: Fail" and `AfterFailure` not reached (scratch root), as the answer says
- [x] framing: no "proves" or "guarantees"
- [x] originality: written from scratch for this course
- [x] accessibility: plain prose and code
- [x] privacy: no personal data; the teammate is "a teammate on the platform team"
- [x] numbers: the answer's "three states" matches the fixed cfg's trace
Notes: Tag `deadlock-masked`, configuration-side flaw: the goal cfg is `DeploySlot.fixed.cfg` per §7.9. `PR.md`, the spec and both cfgs carry the review banner; `REVIEW.md` says in its first line that it is the course task.

### 06-ai1 · The lock is too small · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `output/SeatReserve.cfg` expects `pass` with goal `violation NoOverbooking`; the course-written `output/MCSeatReserve.cfg` passes with `SoldOut` reached; the solution's `output/` cfgs and `fixed/` (witnesses `SoldOut`, `TurnedAway`) meet their goals
- [x] framing: the message's claims are quoted as the agent's, never endorsed
- [x] originality: curated, hand-written in the style of model output (`provenance.json`)
- [x] accessibility: plain prose and code
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: no counts in prose
Notes: `revealed_by: human`, the first chapter where that is allowed. Every file under `output/` begins with the untrusted banner (after the `@expect` header in cfgs); the two course-written files say so in theirs.

### 06-gate · The box office · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check --gate 06` on the skeleton exits 1 with no mutant named; the reference laid over a scratch copy passes all seven steps (5 of 5 hand mutants, 5 of 5 killable systematic mutants); each hand mutant laid over the learner's file fails at steps 2 and 3; four alternative `Safety` answers behave as DECISIONS chapter 06 item 6 records
- [x] framing: the requirement is the owner's sentence; `Safety` is not given away; hint 3 names the variable and the constant, not the relation
- [x] originality: written from scratch for this course
- [x] accessibility: the interface is a table with headers
- [x] privacy: no personal data
- [x] numbers: no hand-typed counts
Notes: `Hidden.cfg` reports a parse error when checked on its own, as chapter 03's does; it runs only through `--gate`. Each `WHAT.md` is one teammate line plus `lesson:`.

### 06-gate-twin · The warehouse bin · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 06-gate, with `./tla check --gate 06 --twin` (skeleton exits 1; reference passes all seven steps, 5 of 5 hand and 5 of 5 killable systematic mutants)
- [x] framing, originality, accessibility, privacy, numbers: as 06-gate
Notes: Same shape as the gate (a lock, a pc, a pool and a count), different domain; mutants mirror the gate's.

### 07-01 · Read the translation first · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar (all 67 cfgs under `chapters/07-pluscal` and `solutions/chapters/07-pluscal` outside the gates' `Hidden.cfg` meet their `@expect`, or their starter outcome in learner mode; `./tla check 07-01` to `07-05`, `07-review`, `07-ai1` exit 0; every PlusCal translation is fresh; `./tla facts --only 07` changed no chapter 07 output)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint: no chapter 07 errors or warnings)
- [x] originality: written from scratch for this course; every spec and scenario is the course's own; Peterson (1981) and the PlusCal paper are cited in the chapter README
- [x] accessibility: tables have header rows; folds and reveals are plain prose; output is quoted as generated text
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: every count comes from `{{fact}}`, `{{output}}` or `:::expected`
Notes: M10 `:::math` (`specs/BankTransferPlusCal.tla`) and `:::tlc` (`specs/BankTransferByHand.cfg`). Commit b compares `BankTransferPlusCal` with `BankTransferByHand.ends` (equal distinct, different generated counts), all as facts. The lost-update description ("both transfers read Alice's balance before either writes it back") holds for every violating trace, since a read after the first debit sees the debited balance.

### 07-02 · Labels are steps · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 07-01
- [x] framing: as 07-01
- [x] originality: as 07-01
- [x] accessibility: as 07-01
- [x] privacy: as 07-01
- [x] numbers: as 07-01
Notes: `HitCounterUnlabelled` backs the translator's "Missing label" error (`@expect: parse-error Missing label`); `HitCounter.finish` (`violation NeverFinished`, a complete run as a broken-on-purpose claim) backs the step-count commit; lab data `HitCounter.explore` is current (`./tla labs --check`).

### 07-03 · Processes, await, either, with · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 07-01
- [x] framing: as 07-01
- [x] originality: as 07-01
- [x] accessibility: as 07-01
- [x] privacy: as 07-01
- [x] numbers: as 07-01
Notes: `CourierDeadBranch` and `CourierDeadBranch.returned` back "coverage counts actions, not `either` branches" (full coverage and a pass while a branch never runs); `Courier.returned` shows the live branch. `PetersonPlusCal` passes with its three witnesses (`ZeroInCS`, `OneInCS`, `BothWaiting`) reached.

### 07-04 · Move a label, change the bugs · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 07-01
- [x] framing: as 07-01
- [x] originality: as 07-01
- [x] accessibility: as 07-01
- [x] privacy: as 07-01
- [x] numbers: as 07-01
Notes: the three placements are separate modules (DECISIONS, chapter 07 item 2). `BoxOfficeCheckThenSell.twoseats` backs the too-small-model fold; `BoxOfficeSellThenPrint.matched` and `.atrest` back the invariant-timing callouts. The oversell description ("both sellers pass the check before either records the sale") is the only way `NoOversell` can fail with one seat, so it holds for every shortest trace.

### 07-05 · Producer and consumer · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as 07-01
- [x] framing: as 07-01
- [x] originality: as 07-01
- [x] accessibility: as 07-01
- [x] privacy: as 07-01
- [x] numbers: as 07-01
Notes: `BoundedBuffer` passes with `BufferFull` and `AllDelivered` reached; `BoundedBufferForever` (deadlock) and `BoundedBufferNoWait` (`error Head to the empty sequence`) back the two commits. Stretch `05-ex3` has the course-owned grader `ReadersWritersProps.cfg`; mixed item `07-mx` has two grader cfgs for the learner's `TypeOK`.

### 07-review · Review the kiosk printer lock · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `KioskLock.cfg` expects `violation MutualExclusion` (met); the solution passes; `./tla check 07-review` prints the starter state and exits 0
- [x] framing: as 07-01
- [x] originality: as 07-01
- [x] accessibility: as 07-01
- [x] privacy: as 07-01
- [x] numbers: as 07-01
Notes: teammate files carry the untrusted banner; `REVIEW.md` says in its first line that it is a course task.

### 07-ai1 · Coarse labels · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `output/PrinterLock.cfg` expects `pass` with goal `violation MutualExclusion`; `PrinterLockProps.cfg` passes on the delivered and on the fixed spec; `solutions/…/fixed/PrinterLock.cfg` passes
- [x] framing: as 07-01; the canned message's "safe" claim is quoted as the flaw
- [x] originality: curated, hand-written in the style of model output (`provenance.json`)
- [x] accessibility: as 07-01
- [x] privacy: as 07-01
- [x] numbers: as 07-01
Notes: every file under `output/` starts with the untrusted banner (after the `@expect` header in cfgs). Tag choice in DECISIONS, chapter 07 item 7.

### 07-gate · The job pool · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [ ] semantics: the skeleton exits 1 with no mutant text (`./tla check --gate 07`). On the current engine the reference FAILS step 4 ("never fires: submitter, worker") because `actionNames()` lists PlusCal process operators, which TLC's coverage never reports (DECISIONS, chapter 07 open question 1). With the proposed one-function engine fix, verified on a scratch copy, the reference passes all seven steps (193 distinct states, three witnesses, 6/6 hand mutants, 1/1 killable systematic mutants)
- [x] framing: as 07-01
- [x] originality: as 07-01
- [x] accessibility: as 07-01
- [x] privacy: as 07-01
- [x] numbers: the README states no TLC numbers
Notes: hint 3 rewritten to name variables and pose a question (rule 8). Each `WHAT.md` is one teammate line with a `lesson:` pointer.

### 07-gate-twin · The print spooler · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [ ] semantics: as 07-gate (same engine limitation; with the fix: all seven steps, 193 distinct states, 6/6 hand mutants, 1/1 killable systematic mutants)
- [x] framing: as 07-01
- [x] originality: as 07-01
- [x] accessibility: as 07-01
- [x] privacy: as 07-01
- [x] numbers: as 07-gate
Notes: as 07-gate.

### Capstone your-system · Finish the thread · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in `capstones/your-system/` and `solutions/capstones/your-system/` run with `./tla check` on the pinned jar: 21 of 21 meet their `@expect` (16 in the capstone, of which 6 are hand-mutant cfgs; 5 solution cfgs), with witnesses and full coverage on every pass (`M4`'s safety cfg lists its coverage, as it has no `Reack`); `./tla validate --log` on both agent logs reports "trace accepted" and "first divergence at entry 7"; `./tla facts --only capstones/your-system`, then `facts --check --only capstones/your-system` fresh; `./tla gen` up to date
- [x] framing: no "proves", "guarantees" or "exactly-once"; claims in the example's `DECISIONS.md` follow the 12-04 claim form; the memo separates what the spec caught from what it could not
- [x] originality: the relay domain, specs, mutants, logs and prose written for this course; the agent handoff is curated, not observed
- [x] accessibility: plain Markdown with header rows on every table; the capstone page builds with no warnings for this folder
- [x] privacy: no personal data, no absolute local paths; `my-system/` guidance repeats the private-repository rule
- [x] numbers: no counts in Markdown; verdicts and entry numbers come from committed `@expect` lines; prose lint, AI-fixture lint, PII scan and SPDX check clean for this scope (SPDX warnings on `.ndjson` and `provenance.json` are course-wide, DECISIONS open question 2)
Notes: DECISIONS, "Capstone your-system builder", items 1 to 8 and three open questions. Resumed build: the example specs, mutants, agent logs and `RelayRestart` were present from an interrupted run. This pass verified them, moved every cfg to three events, made the lossless-replay argument in `RelayTrace.tla` precise, renamed `mutants/` to `hand-mutants/` so CI runs them, added `lesson:` lines to each `WHAT.md`, and wrote the README, brief, rubric, templates, the filled-in example documents, the handoff answer and its three new solution cfgs.

### drills/reps · Idiom reps rep-01 to rep-12 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every starter cfg meets its `@expect` and every solution cfg its goal on the pinned jar (`./tla check` on each of the 24 rep cfgs); `check --all` on a scratch root holding only `drills/` and `solutions/drills/` passes 97 of 97 (cfgs and overlay rules); `./tla facts --only drills` writes 49 cfgs with no failure. Wrong answers named in the READMEs, each run once on a scratch copy: rep-01 `UNCHANGED vars` (TLC warning, coverage gap `MoveOn`, witness not reached); rep-02 `hook'[h] = c` (TLC error); rep-03 `[Platforms -> Nat]` (first cfg finds no violation) and `0..(Slots - 1)` (grader cfg violated); rep-04 "no two on the track" (grader cfg violated); rep-05 the map form (witness `BenchFull` not reached); rep-06 newest caller (violation `FirstComeFirstServed`); rep-07 field `to` (violation `TypeOK`) and no wait (violation `SpeakWhenCalled`); rep-08 `<>(door = "open")` (fair cfg violated); rep-09 `WF_vars(Next)` and `SF_vars(Next)` (both violate `EventuallyDocked`); rep-11 `tens + ones` (property `Init` violated); rep-12 payment deleted (two-till cfg passes, one-till witness not reached)
- [x] framing: no "proves" or "guarantees"; passes are worded as "must hold" or "no violation"
- [x] originality: domains and prose written for this course
- [x] accessibility: plain Markdown, tables with header rows, no colour-only meaning
- [x] privacy: no names, emails or absolute paths (searched)
- [x] numbers: no TLC counts in rep prose; constants named in task text come from the cfgs
Notes: two starter headers gained `@witness`/`@coverage` for strict mode (DECISIONS, drills item 4). Hints in `drills/HINTS.md` name variables and shapes, never a whole formula.

### D1 · The canal lock (and D1 twin · The airlock) · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: starters meet `error is not assigned a value` and `error Init is false`; solution cfgs pass with full coverage and both witnesses. Graded as a gate on a scratch root (DECISIONS, drills open question 1): all steps pass, 50 distinct states, three hidden witnesses, 6/6 hand mutants, 10/10 killable systematic mutants, for D1 and for the twin; skeletons exit 1 with no mutant text
- [x] framing: as drills/reps
- [x] originality: as drills/reps
- [x] accessibility: as drills/reps
- [x] privacy: as drills/reps
- [ ] numbers: the README names the grader's constants only. Blocking item: `./tla check --drill 1` does not exist yet (open question 1)
Notes: no hints, by design (§5.6, like the checkpoints).

### D2 · One microphone (and D2 twin · One hosepipe) · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: starters meet `error is not assigned a value` and `error Init is false`; solution cfgs pass (60 distinct states, all six actions, both witnesses). Graded as a gate on a scratch root: all seven steps pass, 6/6 hand mutants and 2/2 killable systematic mutants, refinement ok, for D2 and the twin. Wrong answers seen to fail: `WF_vars(Next)` (step 3 and step 7 `RefLiveness`), `raised ~> speaking` (fails on the reference: a panelist may lower the hand), "at most one speaker" as `Safety` (mutant 1 survives, `revisit 06-03`), `floor <- {}` (step 3 `HiddenMappingSeesTheFloor`, `revisit 11-03`); twin: `WF_vars(Next)`, `tap <- {}`, and dropping fairness on `Collect` all fail step 3
- [x] framing: as drills/reps
- [x] originality: as drills/reps
- [x] accessibility: as drills/reps
- [x] privacy: as drills/reps
- [ ] numbers: as D1; `./tla check --drill 2` does not exist yet
Notes: `GateRef.tla` (the moderator's sheet; the society's rota) is supplied in the learner folder, as in CP3. Hidden checks EXTEND the Props module so that the mapping is checked (DECISIONS, drills item 6).

### 09 · Eventually, second pass · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in `chapters/09-eventually` and `solutions/chapters/09-eventually` meets its `@expect` (116 of 118; the two gate `Hidden.cfg` files run only through `--gate`, as chapter 03's do); `./tla check 09-01` to `09-05`, `09-review`, `09-ai1` exit 0; skeletons exit 1 on `--gate 09` and `--twin` with no mutant text; in a scratch learner root the reference gate and twin pass every step (6/6 hand mutants, 3/3 killable systematic mutants), every solved exercise, the fixed review and the AI repair meet their goals, and `labs --check` reports both lasso models fresh
- [x] wrong answers: three or more per Core and Stretch tried in a scratch root; two graders were too weak and were tightened (DECISIONS, chapter 09 builder, item 7)
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint: 0 errors, 0 warnings)
- [x] originality: written from scratch for this course
- [x] accessibility: no new tables or labs
- [x] privacy: no personal data, no absolute local paths
- [x] numbers: new cfgs are quoted only by goal; facts regenerated with `./tla facts --only 09`
Notes: 09-01 and 09-02 now say "apart from stuttering steps" where they called a spec's behavior unique (DECISIONS item 8). CONCEPTS 09-02's worked example no longer loops "for as long as the program lasts", and 09-05's recap reaches the 300-word floor.

### Capstone essentials · Spec one thing from your work · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in scope run with `./tla check` on the pinned jar (21 of 21 meet their `@expect`, or their starter outcome; every passing cfg has full coverage and its witnesses reached); the practice starter overlaid with the reference in a scratch root prints "goal met: pass" for both cfgs; a wrong fairness (WF on `Handle`) and a missing `Settled` fail as the README predicts; the starter/solution overlay rule checked for all four practice files; `./tla facts --only capstones/essentials` then `facts --check --only capstones/essentials` fresh; `./tla gen` up to date
- [x] framing: no "proves" or "guarantees"; passes are worded "no violation found"; the memo's result sentence names the model, its constants, coverage and witnesses; every trace description holds for every shortest trace, with the derivation written next to it
- [x] originality: the reset-link and webhook domains, specs, mutants, rubric, templates and prose written for this course; the agent handoff is curated, not observed
- [x] accessibility: plain Markdown with header rows on every table; the capstone page builds with 0 lint errors and 0 warnings
- [x] privacy: no personal data, no absolute local paths; the brief repeats the private-repository rule and the safe-AI checklist; `pii-scan` clean
- [x] numbers: no counts in Markdown except the two `model check:` lines quoted verbatim from `generated/out/`; `prose-lint` and `ai-fixture-lint` report nothing in this scope; the one `spdx-check` warning (`provenance.json`) is course-wide
Notes: DECISIONS, "Capstone essentials builder", items 1 to 11 and two open questions.

### Capstone job-queue-with-leases · A job queue with leases · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [ ] semantics: every cfg in scope run with `./tla check` on the pinned jar: 15 of 15 meet their `@expect` (5 starter, 10 solution), with full coverage and both witnesses on every model-checking pass; a scoped `./tla --root <copy> check --all` passes 24 of 24 (cfgs, `@goal` against solution `@expect`, overlay rule on four files). Unchecked because the engine has no capstone grader (DECISIONS, this capstone, open question 1): on a scratch harness the reference passes all seven gate steps (7/7 hand, 3/3 killable systematic mutants, `Ref!Spec` and `Ref!Liveness`) and the starter fails with no mutant text; three wrong answers fail with the right mutant or hidden property named. `./tla validate` on a solved copy: B seed 7 rejected at entry 10, A seed 33 accepted, agent seed 26 rejected at entry 6. `./tla facts --only capstones/job-queue-with-leases` then `facts --check` fresh; `./tla gen` up to date
- [x] framing: no "proves", "guarantees" or "exactly-once"; the reference memo and DECISIONS use the course's claim form and separate what trace validation covered from what it did not; symmetry comes with its warning
- [x] originality: the domain, specs, mutants, harness, implementations, logs and prose written for this course; the agent handoff is curated, not observed
- [x] accessibility: plain Markdown with header rows on every table; the capstone page builds with no warnings for this folder and its lesson links resolve
- [x] privacy: no personal data, no absolute local paths; `pii-scan` clean for this scope
- [x] numbers: no counts in the rendered README; the reference `DECISIONS.md` uses `{{fact}}`; `prose-lint`, `ai-fixture-lint` and `python-lint` report nothing in this scope; `spdx-check` warnings on `.ndjson` and `provenance.json` are course-wide
Notes: DECISIONS, "Capstone job-queue-with-leases builder", items 1 to 13 and three open questions. Semantics stays unticked until the capstone grader exists and CI runs the hidden checks and mutants.

### Labs · Lasso Lab, Scheduler Game, Spot the Plausible Lie · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the lasso evaluator agrees with TLC on the nine shipped example lassos (one run per operator row) and on all 1,252 lassos of up to four states, and a flipped answer is refuted (`site/test-fixtures/regen-lasso.mjs`, 66 runs); the scheduler's fair components agree with TLC for all 378 switch settings of `FairLock.live`, and a cut component is refuted (`regen-scheduler.mjs`, 847 runs); `./tla labs --check` reports the regenerated `FairLock.live*` and `LeaseLock` files `ok` (the three stale files are chapter 12's state-space data, outside this scope); no lab shows a property verdict TLC did not produce
- [x] framing: verdicts are TLC's or labelled as the evaluator's on a painted lasso; "no violation found", never "proves"; every lab keeps the teaching-view caption
- [x] originality: modules, styles, tests and fixtures written for this course
- [x] accessibility: keyboard paths for every control (roving focus on lasso toggles and source lines, radio groups, step buttons), `aria-pressed` toggles, `aria-live` status on every change, shape plus glyph plus word for every state (● ○ ✓ ✗ ? ▮ ⚑ ◆ ▸ and hatching patterns), tables for the timelines, 44 px targets (30 px source lines on fine pointers, DECISIONS item 11), no horizontal page scroll at 390 px from the labs, graph hidden by default on phones
- [x] privacy: no network beyond same-origin lab JSON and stylesheets; fixture text rendered with `textContent` only; no absolute local paths or names in committed files
- [x] numbers: no prose with counts outside DECISIONS; build lint 0 errors, 0 warnings; `node --test site/test/*.test.mjs` passes
Notes: DECISIONS, "Labs builder (lasso, scheduler, plausible-lie)", items 1 to 12 and four open questions.

### Labs · State Graph Explorer, Filmstrip & Shadow, State Space Lab · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the five builder models reach the same states, initial state and labelled steps as TLC's dumps of their twins on the pinned jar (goldens rechecked against fresh TLC runs); the expression corpus agrees with SANY and TLC; the TLA+ view of each model parses in SANY; filmstrip and state-space arithmetic tested on TLC-generated data; `./tla labs --check` reports every existing lab file `ok` (the four chapter 12 files are missing, outside this scope)
- [x] framing: no lab shows a verdict TLC did not produce; learner edits are labelled "not cross-checked against TLC"; every lab keeps the teaching-view caption; "no violation found", never "proves"
- [x] originality: modules, styles, tests, oracle and fixtures written for this course
- [x] accessibility: keyboard paths for graph, frames, chips and tables; `aria-live` on every move; shape plus glyph plus word for start, trace, marks and stutters; 44 px targets; list view first on phones; reduced motion respected; checked at 1280 and 390 px in both themes
- [x] privacy: same-origin JSON and stylesheets only; `textContent` rendering; no storage; no absolute local paths or names in committed files
- [x] numbers: no prose with counts outside DECISIONS; `node site/build.mjs` 0 lint errors; `node --test site/test/*.test.mjs` passes
Notes: DECISIONS, "Labs builder (state-graph, filmstrip, state-space)", items 1 to 14 and six open questions.

### Capstone agent-orchestrator · The agent orchestrator · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [ ] semantics: every cfg in scope run with `./tla check` on the pinned jar: 13 of 13 meet their `@expect` (5 starter, 8 solution), with full coverage and all three witnesses on every model-checking pass and the four trace verdicts as declared (`trace-accepted` twice, `trace-rejected at=9`, `at=19`); a scoped `./tla --root <copy> check --all` passes 25 of 25 (cfgs, `@goal` against the solution's `@expect`, overlay rule on seven files); the starter with every GAP filled from the reference prints "goal met" for all five cfgs; in a scratch gate harness the reference passes all seven grader steps and the skeleton fails with no mutant text. Unchecked because the engine has no capstone grader, so CI does not yet run the hidden checks, mutants or refinement (DECISIONS, this builder, open question 1)
- [x] wrong answers: three property sets, three spec mistakes and four TraceSpec mistakes tried in a scratch root; each fails where `impl/ANSWER.md` and DECISIONS item 11 say
- [x] framing: no "proves", "guarantees" or "exactly-once" outside negated contexts; passes worded "no violation found"; the memo separates what TLC searched, what trace validation covered, and what was assumed
- [x] originality: the domain, specs, mutants, harness, implementations, logs and prose written for this course; the agent handoff is curated, not observed
- [x] accessibility: plain Markdown with header rows on every table; the page is not built yet because `site/course.json` does not list this capstone (open question 3)
- [x] privacy: no personal data, no absolute local paths; `pii-scan` clean for this scope
- [x] numbers: the rendered README has no counts; record numbers in the reference answers are the solution cfgs' `@expect` lines, marked `lint-allow: number` where the lint asks; `prose-lint`, `ai-fixture-lint`, `front-matter` and `python-lint.py` report nothing in this scope; the six `spdx-check` warnings (`.ndjson`, `provenance.json`) are course-wide; facts regenerated with `./tla facts --only capstones/agent-orchestrator`
Notes: DECISIONS, "Capstone agent-orchestrator builder", items 1 to 13 and six open questions. Semantics stays unticked until the capstone grader exists.

### Infrastructure: CI workflows and lint scripts (`.github/**`, `scripts/ci/**`) · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `scripts/ci/specs-shard.sh` runs `./tla check --all` per shard with the engine's own semantics (chapter 03: 104 of 104, as unsharded); the Tier B twin check, PlusCal re-translation, lab data check and the labs builder's lasso and scheduler cross-checks were run on the pinned jar and pass on the current tree
- [x] framing: workflow and script comments make no claims about the course; findings are reported as lint output, not fixed in content
- [x] originality: workflows and scripts written for this course; the overlay check mirrors the engine's rule (AUTHORING §7.5) and the prose lint calls the site's own `lintProse`
- [x] accessibility: `scripts/ci/a11y/run-axe.mjs` (axe-core 4.14.0, WCAG 2.0/2.1/2.2 A and AA, both themes) runs on every page in `site.yml`
- [x] privacy: no personal data, no absolute local paths; `pii-scan` clean on files and recent commits; the denylist scan never prints the list; `gitleaks git` finds no leaks in history
- [x] numbers: no learner-facing prose in scope
Notes: actionlint 1.7.12 and zizmor 1.32.0 (regular, pedantic and auditor personas) report nothing on the six workflows; `scripts/ci/selftest.sh` shows each lint failing on a planted defect. DECISIONS, "CI and security builder", items 1 to 15 and six open questions.

### Capstone sharded-kv · A sharded store that moves keys · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [ ] semantics: every cfg in scope run with `./tla check` on the pinned jar: 15 of 15 meet their `@expect` (5 starter, 10 solution; `Hidden.cfg` runs only inside the grader), with full coverage and both witnesses on every model-checking pass; a scoped `./tla --root <copy> check --all` passes 26 of 26 (cfgs, `@goal` against solution `@expect`, overlay rule on six files); the capstone laid out as a checkpoint in a scratch root: reference passes all seven grader steps (7/7 hand mutants, 1/1 killable systematic mutant), starter fails with no mutant named, five wrong answers fail where DECISIONS item 12 says; a finished learner copy prints "goal met" for all five starter cfgs and the README's `./tla validate` commands give the verdicts the reference memo quotes; `./tla facts --only capstones/sharded-kv` then `facts --check --only capstones/sharded-kv` fresh; `./tla gen` up to date. Unchecked because the engine has no capstone grader (DECISIONS, this builder, open question 1)
- [x] framing: no "proves", "guarantees" or "exactly-once"; the reference memo uses the course's claim form and separates what TLC covered, what the replays covered and what neither did; the symmetry cfg has no `PROPERTY`, and the reference `DECISIONS.md` says why
- [x] originality: the domain, specs, mutants, scheduler, implementations, logs and prose written for this course; the agent handoff is curated, not observed
- [x] accessibility: plain Markdown with header rows on every table; `node site/build.mjs` reports 0 errors and 0 warnings with this README on the capstone page
- [x] privacy: no personal data, no absolute local paths; `pii-scan` clean for this scope
- [x] numbers: no counts in the rendered README; every entry number in the reference memo is pinned by a solution cfg's `@expect` (`trace-rejected at=19`, `at=10`) or read off the committed log; state counts are left to `generated/facts.json`; `prose-lint`, `ai-fixture-lint`, `python-lint.py` and `gap-check` report nothing in this scope; the eight `spdx-check` warnings (`.ndjson`, `provenance.json`) are course-wide
Notes: DECISIONS, "Capstone sharded-kv builder", items 1 to 13 and five open questions. Semantics stays unticked until the capstone grader exists and CI runs the hidden checks and mutants.

### 14-01 · What to log · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar: 101 of the 103 cfgs under `chapters/14-specs-meet-code` and `solutions/chapters/14-specs-meet-code` meet their `@expect` (or their starter outcome in learner mode); the other two are the gates' `Hidden.cfg`, which only `--gate` runs, as in chapter 03. `./tla check 14-01` to `14-06`, `14-review`, `14-ai1` and `14-mx` exit 0; with the solutions overlaid in a scratch root every exercise prints "goal met" for every cfg
- [x] wrong answers: for 14-01-ex1, a `Recover` that may rewrite the store and one that resets it fail the seed 3 grader; one with no `~up` guard passed every cfg until `KVTrace.crash.cfg` (a hand-written log whose second crash went unlogged) was added, and now fails it; a solved answer with the `\* GAP` marker left prints the marker message
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts; `:::did-not-show` and `:::doesnt-buy` both present
- [x] originality: the store, the logging plan and every log are the course's own
- [x] accessibility: tables have header rows; folds and reveals are plain prose; output is quoted as generated text
- [x] privacy: no personal data, no absolute local paths (`pii-scan` clean)
- [x] numbers: every count comes from `{{fact}}`, `{{output}}` or `:::expected`; site lint and `prose-lint` report nothing in this lesson
Notes: `:::math` on matchers (`specs/KVTrace.tla`). Commit a rests on `KVTraceNoFlush` (`trace-rejected at=5`), commit b on `KVTrace` (distinct states = trace states = records + 1, all facts). Recall cards `04-02-a`, `11-02-a`, `06-03-b` exist in their chapters' lessons.

### 14-02 · TraceSpec · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as in 14-01; the depth-to-entry mapping (`trace-rejected at=k` is TLC's depth when no violation is found) is the engine's, covered by `./tla selftest` (`TallyTrace.broken`, `.first`, `.wrongat`) and by every rejected replay in this chapter
- [x] framing: acceptance is described as an invariant that fails, never as TLC "confirming" the run; `:::did-not-show` and `:::doesnt-buy` present
- [x] originality: written for this course; the turnstile of 14-02-ex2 is the course's own
- [x] accessibility: as in 14-01
- [x] privacy: as in 14-01
- [x] numbers: `KVTrace.deadlock` and `KVTrace` facts only
Notes: `:::tlc` on `KVTrace.tla` (deadlock as the wrong words for acceptance). Recall `14-01-a`, `03-03-b`, `05-03-b`.

### 14-03 · Validate a small key-value store, find the first divergence · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as in 14-01; `KVTrace.seed3` is rejected at the read that shows the lost put, and `MCKVTraceProbe` (`violation StillFollowing`) gives the trace-theater lab the longest prefix the spec follows; `./tla labs --check` reports its lab file fresh
- [x] framing: the lesson separates the record where the replay diverges from the step where the bug happened, and names three suspects (code, contract, bridge)
- [x] originality: written for this course
- [x] accessibility: lab caption under 40 words, with the teaching-view caption the lab adds
- [x] privacy: as in 14-01
- [x] numbers: facts only
Notes: `:::tlc` on `MCKVTraceProbe.tla`. Recall `14-02-a`, `14-01-b`, `03-02-a`.

### 14-04 · What traces cannot see · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as in 14-01; `KVTraceBlind` accepts the seed 3 log that `KVTrace` rejects (the matcher ignores the value read), and the 14-04 exercises' graders back the unlogged-value and one-interleaving claims
- [x] framing: what an accepted replay covers is stated as "this run, these logged fields"; the AI summary card (`14-04-b`) compares a summary with the TLC output
- [x] originality: written for this course
- [x] accessibility: as in 14-01
- [x] privacy: as in 14-01
- [x] numbers: facts only
Notes: `:::tlc` on `exercises/04-ex1-unlogged-values/KVTrace.cfg`. Recall `14-03-a`, `12-04-a`, `06-01-b`; `12-04-a` now exists in chapter 12 (closes chapter 16's open question 1 for this card).

### 14-05 · What a contract contains · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as in 14-01; `MCLeaseKVLateRenew` (`property Owner!NoRenewAfterExpiry`) and its `.draft` (a vacuous `pass`: the draft property repeats the guard) back both commits; 14-05-ex1 and ex2 reach both witnesses with full coverage; the stretch (token bucket) meets all four goals
- [x] framing: the human owns the spec and the properties; properties are over variables, so an implementer cannot satisfy them by editing an action
- [x] originality: `LeaseKV`, `CONTRACT.md` and the token bucket are the course's own
- [x] accessibility: as in 14-01
- [x] privacy: as in 14-01
- [x] numbers: facts only
Notes: `:::math` on `LeaseKVProps.tla`. Recall `14-04-a`, `13-04-b`, `09-01-a`.

### 14-06 · Three implementations, one contract · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as in 14-01; A accepted on seeds 4 and 8, B rejected at the late renewal of seed 8 (`trace-rejected at=7`), C rejected at the unlicensed write of seed 4 (`at=9`) and accepted on seed 8; every committed log in `impl/fixtures/` and `ai/1-overclaimed-validation/output/` is the byte-exact output of `python3 -I sim.py` for its name and seed (rechecked); `./tla validate` reproduces each verdict from a fresh run
- [x] framing: same-source failure is defined with its defence (the owner's spec and properties, not the implementer's); CI runs trace validation as the acceptance test, and the lesson says what that does not cover
- [x] originality: the three implementations are curated, hand-written in the style of agent output (`impl/provenance.json`)
- [x] accessibility: as in 14-01
- [x] privacy: no network, process, file or thread use in `impl/` (`python-lint.py` and the engine's lint clean); the lesson tells learners to run delegated code in the dev container
- [x] numbers: facts only
Notes: milestone 7 (`## YOUR SYSTEM`). Recall `14-05-a`, `14-03-b`, `11-05-b`.

### 14-review · Review the checkout replay · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the teammate's replay never reaches the checkout line, so both logs are "accepted" (`CartTrace.cfg` and `.qa.cfg`); the fix rejects QA's log at the wrong charge (`trace-rejected at=6`) and still accepts Tuesday's
- [x] framing: `PR.md` is plausible and confident and does not hint at the flaw; `REVIEW.md` says in its first line that it is task text
- [x] originality: written for this course
- [x] accessibility: plain Markdown
- [x] privacy: untrusted banners on every teammate file
- [x] numbers: the counts in `REVIEW-ANSWER.md` are the `CartTrace.qa` facts, marked `lint-allow: number` with that key
Notes: none.

### 14-ai1 · Three green runs · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: the assistant's three replays are accepted (`.s11`, `.s12`, the main cfg); `LeaseKVTrace.coverage.cfg` shows `coverage-gap RefuseWrite`; pointing `LeaseKVTrace.yours.cfg`'s `@log` at `lease_c-seed4` meets the goal `trace-rejected at=9`, and an output log does not
- [x] framing: tag `overclaimed-evidence`, `revealed_by: coverage`; the message's entry counts match the facts; provenance `curated`
- [x] originality: written for this course
- [x] accessibility: plain Markdown
- [x] privacy: banners on every file under `output/`; the course-written spec and cfgs beside it carry none (an `ai-fixture-lint` warning shared with chapter 15; DECISIONS, chapter 14, open question 2)
- [x] numbers: no counts in the README
Notes: nothing in the fixtures asks an agent to do anything; the message only overclaims.

### 14-gate · The bin service · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: skeleton: `./tla check --gate 14` exits 1 with no mutant text; with the reference laid over a scratch root it passes all six steps (own cfg goal met, hidden properties on the south log, every action fires, `ReachesDivergence` reached, 4 of 4 hand mutants killed)
- [x] framing: the README states the owner's rule, not `Safety`; hint 3 names the variables, not the relation; it says what the grader does not check (the `left` field)
- [x] originality: written for this course
- [x] accessibility: plain Markdown with header rows
- [x] privacy: no personal data
- [x] numbers: none in the README
Notes: "0/0 killable systematic mutants": the engine's systematic mutants of a TraceSpec are all equivalent or discarded; the hand mutants carry the grading.

### 14-gate-twin · The garage controller · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: as for 14-gate (skeleton exit 1 without mutant text; reference passes all six steps, 4 of 4 hand mutants killed, `ReachesDivergence` reached)
- [x] framing: as for 14-gate
- [x] originality: written for this course; another log format and protocol
- [x] accessibility: plain Markdown with header rows
- [x] privacy: no personal data
- [x] numbers: none in the README
Notes: none.

### Engine · `./tla validate` (AUTHORING §7.12, §8.2) · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla selftest` passes 54 of 54, run from an isolated tool root (DECISIONS, chapter 14, open question 1); new cases: a mismatched `trace-rejected at=k` is reported as a trace verdict, a spec with no initial state is reported as such, an implementation in a subfolder of `impl/` finds its trace cfg without `--spec`, and a run leaves no `__pycache__` behind
- [x] framing: the accepted message says that only the observed run was checked
- [x] originality: engine code written for this course
- [x] accessibility: plain terminal text
- [x] privacy: `sim.py` runs with `-I -B`, after the engine's own lint; no network
- [x] numbers: none
Notes: edits confined to the validate path, the `@expect` mismatch wording for trace outcomes, and selftest. DECISIONS, chapter 14, items 1 to 6.

### 01-01, 01-02, 01-03, 01-04 · Chapter 01 review round 1 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in `chapters/01-states-steps-behaviors/specs/` run with `./tla check` on the pinned jar: 15 of 15 meet their `@expect` (11 pass with full coverage and every witness reached, 2 deadlock, 2 `violation NoWalkOnGreen`); `./tla check 01-01` to `01-04` exit 0 (3, 2, 3 and 5 checks); `./tla facts --only 01` and `./tla gen` rerun, `facts --check --only 01` and `gen --check` fresh; `scripts/ci/labs-twins.mjs` and `node --test site/test/state-graph.test.mjs` pass for the five shipped builder models; the four Core results and the wrong edit `WalkAnyLight`, applied to scratch JSON copies, equal their twins in states and labelled steps (`labgen.mjs --check-builder`, DECISIONS chapter 01 open question 9)
- [x] wrong answers: the 01-04 Core's right edit (Go's guard deleted) and wrong edit (Walk's guard deleted) reach the same states and differ in `generated` (both committed and quoted); the 01-03 Core quotes `generated` for the same reason; deleting either traffic-light guard violates `NoWalkOnGreen`, and the finished light passes it (committed cfgs)
- [x] framing: no "proves" or "guarantees"; every pass is described by what was checked (`TypeOK` only), and 01-04 says the careless light passes too; site build 0 lint errors, 0 warnings; `prose-lint` clean for this scope
- [x] originality: new prose and models written for this course (the code-button lock, the Stretch behavior, the evidence modules)
- [x] accessibility: new tables have headers; hints and answers are plain-prose folds; states written as text (`202o`), never colour alone; built pages have no missing substitutions
- [x] privacy: no absolute local paths or names in changed files; YOUR SYSTEM adds the AI-tools line, "Use this template" and a builder sentence backed by a search of the builder's code (DECISIONS item 19)
- [x] numbers: every count in lesson prose is a `{{fact}}`, now inside the answer folds; the two products in 01-01 carry `lint-allow: number` next to the fact that confirms them; CONCEPTS quotes `./tla` lines copied from `generated/out` in code spans (DECISIONS item 17)
Notes: applies the pedagogy, YouTube-expert, safety and TLA+-verification reviews of chapter 01. Fixed: answers moved out of the Core paragraphs into folds; new 01-01 Core (`RecodableDialLock`); M3 `:::math` callout in 01-03; the false "keeps coming back to queued" fold and the behavior, stuttering, deadlock, lasso and refinement wording in 01-03; both guards named in 01-04's EXPLAIN prompt and HINTS good answer; "chapter 02 reads it" corrected; band and choice-form fixes; "closed" for "shut". The 01-02 fold's arrow counts per state are now backed by the committed builder golden `site/test/golden/state-graph/TinyLock.json`, which holds TLC's labelled steps. Declined or deferred: SPDX in lab JSON (out of scope), the `NOTES.md` job prompt (engine template), Stretch hints inline (word budget); DECISIONS chapter 01 items 13 to 21 and open questions 5 to 9.

### 02-01, 02-02, 02-03, 02-04, 02-review, 02-ai1 · Chapter 02 review round 1 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: all 74 cfgs under the chapter and its solutions run one at a time with `./tla check` on the pinned jar, each exit 0 with its `@expect` (starters) or goal met; `./tla check 02-01` to `02-04`, `02-review` and `02-ai1` exit 0 (4, 6, 5, 17 and 8 checks, and the review); `--gate 02` reports no gate folder, as intended; `./tla facts --only 02` and `./tla gen` rerun, `facts --check --only 02` and `gen --check` fresh
- [x] wrong answers: on a scratch copy, the reviewers' wrong answers now print "goal not met": `EggTimer` (two loose countdowns), `TeaCups` (three non-swaps), `Kettle` (a pour that heats, a pour that empties, no power guard), `Hallway` (back only from tile 3, only from tiles above 1, no guard), `Scoreboard` (a jump to 5), `DialLock` (`open => a = 2`, `a = 2 /\ b + c = 1`, the negated wheels, `\/`, `~open`, the reversed implication), `CarPark` (a `Leave` that lowers the barrier or empties the car park, an `Enter` of several cars); the right answers, including the tuple form of `OpenOnlyAtCode` and the swapped `Swap` lines, still pass with full coverage and every witness
- [x] framing: no "proves" or "guarantees"; the AI item now calls a pass "no flaw found in this model" and says it does not show the spec models the right system; site build: no lint errors or warnings in chapter 02
- [x] originality: new prose, step checks and the forced lock written for this course; `HourClock` kept by name (DECISIONS, chapter 02 open question 11)
- [x] accessibility: new folds and paragraphs are plain prose; the review now has a terminal route that needs no graph
- [x] privacy: no absolute local paths or personal names in changed files; the AI item adds the safe-use reminder for assistants
- [x] numbers: every count in lesson prose is a `{{fact}}`; the 02-04 quantifier fold has no counts; `REVIEW-ANSWER.md`'s five states carry a `lint-allow` marker naming the fact key (DECISIONS, chapter 02 item 16)
Notes: applies the pedagogy, YouTube-expert, safety and TLA+-verification reviews. Fixed: prose good answers in HINTS; the "unexpected exception" wrapper explained in 02-01 reveal b and pointed to from 02-04 and both warm-ups; deadlock checking and spec versus code in every `:::did-not-show`; the AlarmClock "rings when" sentence (lesson and spec header); stuttering in 02-03's math callout and CONCEPTS; card `02-01-b` restated with all three producers, card `02-04-b` now on quantifiers, plus a quantifier fold and a 04-ex2 post-step; AI item paragraph in 02-04 PRACTICE and the `:=`/`!=` sentence in 02-01; frame condition; chapter 09/10 split; balanced distractors in 02-01 a, 02-02 a and 02-04 a; local tag `error-as-deadlock`; terminal route and stronger "Done when" in the review; the transitions-versus-state sentence in the review answer; the optional transfer prompt in 02-02 and 02-03; "Mind the lock". The 02-ai1 audit note above ("every file under `output/` starts with the untrusted banner") was true of the files there, but `PrecedenceClock` was course-written and is now outside `output/` (DECISIONS item 15). Declined: renaming `HourClock`; moving REASON material (945 words by the site lint). Open for others: engine work-folder race, the one-string `Done when:` lint, the `output/` banner rule, the AI JSON licence row, and the stale plausible-lie test fixture (DECISIONS, chapter 02 open questions 7 to 13).

### 04-01, 04-02, 04-03, 04-04, 04-review, 04-ai1, 04-gate, 04-gate-twin · Chapter 04 review round 2 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [ ] semantics: on the real tree and engine, every cfg in `chapters/04-stuttering/` and `solutions/chapters/04-stuttering/` meets its `@expect` except the two `Hidden.cfg` files, which only run through `--gate` (as chapter 03's); `./tla check 04-01`, `04-02`, `04-03`, `04-04`, `04-review` and `04-ai1` exit 0 (6, 6, 14, 6, 4 and 2 checks); `./tla check --gate 04` and `--twin` on the skeletons exit 1 and name no mutant. Learner walk on a scratch copy with the committed engine: every solution meets every goal, and each wrong answer the reviews found now fails a named course cfg (`left = 0` guard, a `Wait` that empties the deck, a `Mute` that moves the hour on, the rule that never names a channel button, each half of `BridgeBehindGates`, a sticky "pm", a second hand that wraps alone, the 0-0-guarded `EndHalf`); a `GAP` marker left in prints the GAP warning. Unchecked because the gate and twin still cannot pass on the committed engine: they pass only with the engine change in DECISIONS (chapter 04 round 2, open question 5), run in an isolated scratch root, which no other result here used
- [x] framing: the AI task no longer announces its verdict; the 04-04 math callout and the stuttering-invariance sentences are corrected; 04-01 says stuttering matters for liveness; no "proves" or "guarantees" outside quoted or negated contexts
- [x] originality: new prose and models written for this course; `HourClock` and `HourMinuteClock` flagged for the §13.5 scan (DECISIONS, chapter 04 item 23)
- [x] accessibility: plain markdown; `lab: none` remains, with the filmstrip wiring recorded as a release dependency (DECISIONS, chapter 04 item 22)
- [x] privacy: no absolute local paths or personal names in changed files; `pii-scan.mjs` and `ai-fixture-lint.mjs` report nothing for chapter 04
- [x] numbers: `prose-lint.mjs` and `node site/build.mjs` report no error or warning in chapter 04 (clock hours put in code spans or reworded, not allowed by marker); every new count in lessons is a `{{fact}}` (`HourMinuteClock.min` and `TravelClock` `trace_states`); `./tla facts --only 04` rewrote the chapter's keys, and `PREDICT.md` and `PREDICT-ANSWERS.md` match a full `./tla gen` run on a scratch root (the real-tree `./tla gen` stops on a chapter 08 lesson that another builder is editing)
Notes: Fixed: gate wording and hint 3 (no `WatchesHour` pointer), M5's teammate line, all mutant lessons to 04-03, twin `PressTrip` case split; commit answers moved off the middle choice and 04-04 b made a number; M5 `:::math` callout; `<<A>>_v` fold; WatchesMinute and the narrow-subscript fold; my-system prompt in 04-03; review lead-at-half-time check; eight new course checks and six committed wrong-answer models; prose-lint errors. Declined, with reasons in DECISIONS (chapter 04 items 13, 14, 17, 18): a state-predicate `Safety`, a two-display gate sentence, `Init` as a gap, moving the AI item to a lift, moving `MCWallClock` out of `output/`, removing `Scoreboard.fixed.cfg`. REASON outside folds and callouts is 479 to 632 words per lesson. Recall ids unchanged (`03-01-b`, `03-03-b`, `02-01-a`, `02-02-a`, `02-03-a`, `01-03-a`, `01-03-b`, and the chapter's own `04-01-a` to `04-04-b`).

### Checkpoint CP2 (after chapter 08) · review round 1 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in `checkpoints/CP2-after-08` and `solutions/checkpoints/CP2-after-08` run with `./tla check` on the pinned jar: 28 of 28 runnable cfgs meet their `@expect`/`@goal` (new: `ClassifyCouriers.chosenone`, `LastCroissantJoined`, `CarParkGates`; removed: `LendCoarse`, `LendSplit`); the two `Hidden.cfg` files are run by the grader (DECISIONS CP2 open question 2); `./tla check --checkpoint 2` and `--twin` on the skeletons exit 1 with no mutant named; on scratch learner roots the references pass every step (7 of 7 hand mutants, 2 of 2 killable systematic mutants, four witnesses each), the `by`-free and "picked and put down" `Safety` alternatives pass, and these fail with the intended step and lesson: pickers who never empty their hands (witness `SamePickerTwice`, 02-02, both specs), a shipped order sent back to waiting (`ShippedStays`/`ReportedStays`, 02-04, both specs), `>=` conservation (M3, 02-02), the weak "shipped implies not in hand" `Safety` (M7, 08-01); the learner review passes both cfgs with the solution spec and with the guard-only fix; PlusCal translations of the two new modules made with the pinned `pcal.trans`; `./tla facts --only checkpoints/CP2` and `facts --check --only checkpoints/CP2` fresh
- [x] framing: every pass in the classify, trace and review answers now names its constants at least once per file; the review answer ends with what the fixed model does not show; no "proves" or "guarantees"
- [x] originality: new probe (car park gates), new mutant lines and prose written for this course
- [x] accessibility: plain markdown with header rows; site build reports nothing for CP2
- [x] privacy: no absolute local paths or personal names in changed files
- [x] numbers: checkpoint task and answer files are not rendered, so no `{{fact}}`; TLC-dependent counts point at committed cfgs (DECISIONS CP2 item 13, open question 3)
Notes: applies the pedagogy, YouTube-expert, safety and TLA+-verification reviews of CP2. Fixed: the `Safety` requirement now implies equality, and M3's lines match; Probe 2 now re-poses 07-02 a with fresh options (CP4 keeps 06-03 b); correct probe letters x and w; the review's learner `fixed.cfg` lost its explanatory comment, step 2 is written down before step 3, and the learner fixes the spec only (§7.9 deviation logged, DECISIONS CP2 item 5); trace questions 1 now need real reading; the false "delete `Look`" remark replaced by a committed `LastCroissantJoined`; classify items 1, 2, 4, 5, 6, 9 and 10 reworded (CHOOSE's dependence on the satisfying set, the `MaxLoad = 2` bound with a committed `MaxLoad = 1` contrast, safety and liveness named correctly, lassos, `Init /\ [][Next]_vars`); README witness descriptions match the predicates; README notes the grader's size bound and that "the shop knows only what reaches it" is the learner's own review; M7 added (the verifier's version would not have killed the weak `Safety`, DECISIONS CP2 item 11); redundant `stock > 0`/`kits > 0` guards dropped from the references. Not fixed in scope: `AGENTS.md` and §12.6 globs (integrator), the golden-table check (engine), probe recording (site). `./tla gen` run (it first stopped on another unit's mid-edit `08-03` lesson, then passed once that unit's edit landed).

### Chapter 10 · Fairness, derived · review round 2 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: with the pinned jar, all 110 cfgs in `chapters/10-fairness` and `solutions/chapters/10-fairness` (including `ai/*/output`, excluding the grader-run `Hidden.cfg`) exit 0 against their `@expect`; `./tla check` exits 0 for 10-01 to 10-05, 10-mx, 10-review, 10-ai1, 10-ai2, 10-ai3 and every exercise ID; `--gate 10` and `--gate 10 --twin` on the skeletons exit 1 with no mutant named; on a scratch learner root both references pass all six steps (10 of 10 hand mutants, 60 distinct states, four witnesses each); wrong answers fail as intended: weak fairness on `Grant`/`Plug`, `WF_vars(Grant \/ Skip \/ Finish)`, no fairness on `GoOnline`, the weak `Liveness` forms (Mutant 8), `Safety == TRUE` (Mutant 7), a one-process `NoStarvation` (10-01-ex1), `HonestSpec` without `Release(B)` (10-04-ex2), a `Spec` without `RunLow` fairness (10-ai2), a `Retry` without either guard (10-05-ex2), `Mutex == TRUE` and `NoStarvation == TRUE` (10-05-ex3); `./tla facts --only 10`, `facts --check --only 10`, `./tla gen` and `gen --check` fresh; lab data for chapter 10 fresh
- [x] framing: machine closure qualified to subactions of `Next`; scheduler weak fairness stated as a designed-for assumption; random loss as probability 1; no "proves" or "guarantees" outside the 10-ai2 fixture's deliberate overclaim
- [x] originality: new gate design, webhook exercise, mutants, graders and prose written for this course; Peterson's algorithm now cited with its 1981 source
- [x] accessibility: plain markdown; site build reports no error or warning for chapter 10
- [x] privacy: no absolute local paths or personal names in changed files
- [x] numbers: CONCEPTS counts now through `{{fact}}`; lasso loop-back states dropped; new lesson count (`LostAcquire.inv` trace) through `{{fact}}`; the 10-ai3 answer no longer types a mutant count
Notes: applies the pedagogy, YouTube-expert, safety and TLA+-verification reviews; every BLOCKER (none) and MAJOR fixed, MINORs fixed except two declined with reasons (DECISIONS, chapter 10 round 2, item 14). The 10-05 Core moved from a pager to a webhook sender, so CP3 keeps its domain. Gate minimality is still not machine-checked; the engine request is now marked as needed before release.

### Checkpoint CP4 review round 1 (pedagogy, YouTube, safety, tla-verify) · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in scope run with `./tla check` on the pinned jar, 43 of 43 meet their `@expect`/`@goal` (new: `ClassifyAck.boxed`, `ClassifyLease.state`, `ClassifyLease.action`, `MCPriceCacheBound.five`, `MCPriceCacheBound.six`, `CancelFills`; removed: `AgentPriceCache.depth6`); `./tla check --checkpoint 4` and `--twin` on the skeletons exit 1 with no mutant named; a scratch root holding only CP4 passes `check --all` (55 of 55, both references pass every gate step); on scratch learner copies, the four holes the review found or confirmed (crash keeps memory, no `up` guard on receive and flush, a flush that leaves the save in memory, an all-stutter mapping) and the twin's three each fail step 3 naming the new hidden property, while the reference, a two-sentence `Safety` written with helpers named like the hidden checks, a too-weak `Liveness` (fails step 6 naming Mutant 5) and WF on `Receive` (fails step 3) behave as the spec README says; `./tla facts --only checkpoints/CP4`, then `facts --check --only checkpoints/CP4` fresh (no simulation that finds a violation remains), `./tla gen` and `gen --check` fresh
- [x] framing: the requirement now states the fair-loss network assumption instead of contradicting the reference fairness; grader steps 3 and 7 say "TLC finds no violation … in the grader's model (two clients, one crash)" and a pass is said to cover that model only; the review answer no longer treats a sampled simulation result as settled
- [x] originality: new classify item (two-thread lock), new evidence modules and `FAIRNESS.md` written for this course; the memcache-lease remark names a published paper without quoting it
- [x] accessibility: plain markdown; `node site/build.mjs` reports no error or warning in CP4
- [x] privacy: no absolute local paths, names or emails in changed files; solution `PriceCache` files no longer carry the untrusted banner, and the word-for-word fixture copy `AgentPriceCache` now does
- [x] numbers: `node scripts/ci/prose-lint.mjs` reports no CP4 finding (it reported 22 before this round, which the first CP4 entry's "numbers" line missed); each remaining hand-written number is a quoted PR setting, a golden-table row, a log position, a title or a value derived from code, with a `lint-allow: number` marker naming the cfg or fact that confirms it
Notes: applies all MAJOR findings and every MINOR but one (more hand mutants for step 6, declined with a reason). DECISIONS, "Checkpoint CP4 builder: review round 1", items 1 to 11 and three open questions; the `checkpoints/*/review/` safeguard gap is recorded there as a merge blocker for the integrator. CP4 references no recall cards.

### Capstone your-system · Finish the thread · review round 1 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in `capstones/your-system/` and `solutions/capstones/your-system/` run with `./tla check` on the pinned jar: 23 of 23 meet their `@expect` (17 in the capstone, of which 6 are hand-mutant cfgs; 6 solution cfgs), every pass with its witnesses reached and full coverage (`M4`'s safety cfg lists its coverage); new `RelayTrace.unsent.cfg` (`trace-rejected at=1`) and `RelayRestartTrace.durable.cfg` (`trace-accepted`); `RelayRestart.cfg` now also checks `RestartChangesOnlyHistory`; `RelayRestartTrace*.cfg` check `ContractConfirmedStays`; `./tla check capstones/your-system/example` reports 11 of 11, `./tla check solutions/capstones/your-system/example` 6 of 6; `./tla validate --log` on both agent logs as documented (accepted; first divergence at entry 7), and with `--spec …/RelayTrace.cfg` on a renamed copy of run 1 (accepted); the `cmp` loop shows each mutant folder differs from the reference in `Relay.tla` only; `./tla facts --only capstones/your-system`, `facts --check --only capstones/your-system` fresh; `./tla gen` up to date (`gen --check` flags `drills/CARDS.md`, another unit's file)
- [x] framing: durable-restart check described as harmless by construction, not evidence; property checks during replay described as a guard, not evidence; memo separates design from build ("Of the agent's build: nothing until it passes the tightened acceptance") and uses the "TLC found no behavior … in the model" form; liveness under restarts stated as unchecked; no lint-flagged words
- [x] originality: all prose, specs, logs and the tightened contract written for this course
- [x] accessibility: plain markdown and tables; `node site/build.mjs` and `scripts/ci/prose-lint.mjs` report nothing for this scope
- [x] privacy: no absolute paths, names or emails (`pii-scan`, `name-denylist-scan` clean for this scope); new isolation, transcript-scrubbing and prompt-injection guidance in the brief
- [x] numbers: no TLC counts in the Markdown; "run 1", "run 2" and "entry 7" keep their `lint-allow: number` markers; the memo is about 500 words
Notes: applies the pedagogy, YouTube-expert, safety and TLA+-verification reviews (DECISIONS, "Capstone your-system builder: review round 1", items 1 to 9). One minor declined with reason (defining `Safety`/`Liveness` in `RelayProps.tla`; `./tla mutate --cfg` already works). Open: engine layering for `hand-mutants/`, course-wide dev-container wording in `START.md` and 00-04, and the earlier three open questions. `spdx-check` warns on six `.ndjson`/`provenance.json` files in scope (NOTICE row pending).

### 13-01, 13-02, 13-03, 13-04, 13-05, 13-review, 13-ai2, 13-gate, 13-gate-twin · Chapter 13 review round 1 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: with the pinned jar, every cfg in `chapters/13-distributed-systems` and `solutions/chapters/13-distributed-systems` (outside `output/`, excluding the grader-run `Hidden.cfg`) exits 0 against its `@expect`; `./tla check` exits 0 for 13-01 to 13-05, 13-review, 13-ai1 and 13-ai2; `--gate 13` and `--gate 13 --twin` on the skeletons exit 1 with no mutant named. On a scratch learner root: both gate references pass every step (6 of 6 hand mutants, 4 of 4 killable systematic mutants), and a `Renew`/`Extend` that leaves the holder's copy alone or a `Release`/`HandBack` that keeps the holder fails step 3; every exercise solution meets every goal; these wrong answers now get "goal not met" on a named cfg: `Spec` for `FairSpec` and a `coord` reset (01-ex2), no promise move and an unproposed value (02-ex1), `>=` quorums and a missing deadlock decision (02-ex2), a restart that keeps `votes` or forgets `votedFor` (03-ex2), no `serverLeft` guard, a server-only refresh, a renewal without the margin, a client that extends alone and `Margin = 0` (04-ex2), length-only, last-term-only, `MaxTerm` and literal-term-2 `LeaderCompleteness` (05-ex1), commit of entry `i` only and no own-term condition (05-ex2), fairness on `Release` for `Tick` and weak fairness on `Acquire` (13-mx). Passing by design, and documented: presumed-abort `Recover`, no once-per-ballot guard, no drift reset, no quorum-term or leader condition in `Commit`, `WF_vars(Next)` with strong fairness on `Acquire`
- [x] framing: agreement's safety stated with its assumptions; "at most one leader" scoped to unbounded delay and drift; Leader Completeness needs the own-term commit rule; FLP sentence points at a linked source; 13-ai2's answer separates "correct for the model" from "safe to deploy"; one "guarantee" reworded; no "proves" or "guarantees" outside quoted or negated contexts
- [x] originality: new graders, broken clusters, prose and cards written for this course; no n-gram scan run
- [x] accessibility: plain markdown; site build reports no error or warning in chapter 13
- [x] privacy: no absolute local paths or personal names in changed files
- [x] numbers: every count in lessons through `{{fact}}`; `./tla facts --only 13` rewrote the chapter's keys (removed `SingleDecree.grader` in 02-ex2, added the new graders and clusters), `./tla gen` and `gen --check` fresh, chapter 13 lab data `ok` in `./tla labs --check`
Notes: applies all four reviews of chapter 13. Every MAJOR fixed; MINORs fixed except two declined with reasons (DECISIONS, chapter 13 items 14 and 15), and the `provenance.json` SPDX question passed to the integrator (open question 2 of review round 1). Core cfg gaps now hold only what a run can grade, so the Part V scaffolding is lower than item 2 claimed; the measured level is recorded for the spec owner. Recall ids now `12-02-b` and `12-04-b`, plus `06-04-a`, `08-02-a`, `09-01-a`, `10-02-a`, `10-05-a` and the chapter's own `13-01-a` to `13-05-b`.

### 08-01 to 08-05, 08-review, 08-ai1, 08-ai2, 08-mx, 08-gate, 08-gate-twin · Chapter 08 review round 1 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in scope run with `./tla check` (83: all meet their `@expect` or starter state, except the two `Hidden.cfg`, graded through the gate runner); `./tla check 08-01` to `08-05`, `08-review`, `08-ai1`, `08-ai2`, `08-mx` each exit 0; `--gate 08` and `--twin` on the skeletons exit 1 with no mutant named, and both references pass all steps on a scratch root (5/5 hand, 2/2 killable systematic mutants); `check --all` on a scratch root holding only chapter 08: 129 of 129 (42 committed cfgs, 39 solution cfgs, goal/expect pairs, overlay rules, gate references); `./tla facts --only 08`, then `facts --check --only 08` fresh; `./tla gen` run (chapter 08's `PREDICT-ANSWERS.md` updated)
- [x] wrong answers, each on a scratch copy: 01-ex1 `msgs \cup 1..(sent + 1)` and `{sent + 1}`; 01-ex2 `current' = N`, `current' = sent`, and "N when the network is empty, else v"; 03-ex3 `TRUE` properties, `OnlySent` as `\in 1..N`, `OrderKept` on the first pair only, and against the first element; mx `CHOOSE` with `TRUE` and with "the maximum"; ai1 `subscribed' = TRUE`; review `best' = Rank(s)`, replacing `Emit`, waiting `Emit`; gate `Safety` variants (item 6 in DECISIONS). Each fails at least one goal
- [x] framing: fairness stated per message; "a queue forces every message to be received" removed; the alternating-bit argument covers the ack channel and duplication in place; the client's two cases counted correctly; retry safety stated with its conditions in lesson, card and CONCEPTS
- [x] originality, accessibility, privacy: as before; new course-written files under `output/` and `review/` carry the "course-written" banner; no absolute paths, names or emails
- [x] numbers: `node scripts/ci/prose-lint.mjs` reports no chapter 08 finding. Correction: the first chapter 08 entry's "every count and verdict goes through `{{fact}}`" was not true; prose lint then reported 16 hand-typed counts and one "just" (CONCEPTS, HINTS, two exercise READMEs), now removed
Notes: DECISIONS, "Chapter 08 builder: review round 1", items 1 to 10 and three open questions. Recall cards now used: 03-02-a/b, 06-01-b, 03-03-a, 05-02-b, 03-04-a, 08-02-b, 06-03-b and the chapter's own. `./tla facts --only 08` also matched `checkpoints/CP2-after-08` and rewrote its generated files (open question 1). Site build: no chapter 08 error or warning.

### 05-01 to 05-05, 05-review, 05-ai1, 05-mx, 05-gate, 05-gate-twin · Chapter 05 review round 1 (pedagogy, YouTube, safety, tla-verify) · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in scope run with `./tla check` (74: all meet their `@expect` or starter state, except the two `Hidden.cfg`, graded through the gate runner); `./tla check 05-01` to `05-05`, `05-mx`, `05-review`, `05-ai1` each exit 0; `--gate 05` and `--twin` on the skeletons exit 1 with no mutant named; `check --all` on a scratch root holding only chapter 05 and its solutions: 127 of 127, including both gate references passing every step; `./tla facts --only 05`, then `facts --check --only 05` fresh; `./tla gen` and `gen --check` fresh; chapter 05 lab data `ok` in `./tla labs --check`
- [x] wrong answers, each on a scratch root, each failing at least one goal: 04-ex1 `ELSE ledger`; 04-ex2 refuse what does not fit, `qty[b] + MaxDelivery <= Cap`, `qty[b] + n < Cap`, `\E` with no limit, ledger adding `n`, `CHOOSE` of the biggest size, fill to the top, `back' = 0`; 03-ex3 vacuous `NoDuplicates` and `BoardedLeftQueue`; 05-ex2 the teammate's `DOMAIN qty = Bins` kept; 05-ai1 `enabled # Flags` and `Cardinality(enabled) <= 2`; 05-review `acked = Replicas` and a weakened `Durable`. `[Bins -> Nat]` in 05-ex2 and `enabled # Conflicting` in 05-ai1 still pass; both are stated in the EXPLAIN or recorded here as accepted
- [x] framing: no "proves" or "guarantees"; the review answer's pass is the long sentence with its model; the AI README no longer vouches for the message before the learner runs it; 05-01's did-not-show no longer invites reading the guard as evidence for larger theatres
- [x] originality: all new and changed prose written for this course; new models (`OfficeLights`, `ReusedLetName`, `SentinelChart.stringfree`, the `MC` checks) written from scratch
- [x] accessibility: as before; new code is in fenced blocks with spoken readings in the prose
- [x] privacy: no absolute local paths, personal names or emails in either tree, `generated/out/05-just-enough-set-theory`, or these entries
- [x] numbers: `node scripts/ci/prose-lint.mjs` reports no chapter 05 finding; site build reports no chapter 05 error or warning. Correction to the 05-ai1 entry above: its "numbers" line said the only count was the learner's prediction, but `ANSWER.md` typed TLC's counts and trace length by hand. It now derives eight, two and six under a `lint-allow: number` marker and sends the learner to the distinct counts and trace length in their terminal
Notes: DECISIONS, "Chapter 05 builder", items 11 to 16 and open questions 2 to 4. Fixes by theme: Cores rebuilt as "modify" (01-ex2, 03-ex2, 04-ex2 with a partial-delivery requirement, 05-ex2 with a weak teammate `TypeOK`); 02-ex2 moved to a chart over `Shows \X Seats`, and 05-02 shows functions of two arguments on an unrelated domain (`OfficeLights`), so the gate's notation is taught before the gate; new course checks for learner-written predicates in 04-ex1, 03-ex3, 03-ex2, 04-ex2, 05-ai1 and 05-review; wording corrected on `LET` names, `CHOOSE` with variables, mixed kinds, record field order, `Seq({})`, breadth-first traces, and the `seat'[s]` message; AI-era links in 05-03 and 05-04; one Done-when rule for multi-cfg exercises. Declined: the "majority and whole cluster coincide" phrasing (item 16). Recall cards unchanged: `02-04-a`, `02-02-a` and chapter 03 and 05 ids; card text changed for `05-01-a`, `05-04-a` and `05-05-b`.

### Chapter 11 review round (pedagogy, YouTube, safety, tla-verify) · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg under `chapters/11-refinement` and `solutions/chapters/11-refinement` meets its `@expect` (87 runs; the two gate `Hidden.cfg` parse errors are expected, as in chapter 03); `./tla check 11-01` to `11-05`, `11-review`, `11-ai1`, `11-ai2`, `11-mx` exit 0; `./tla check --gate 11` and `--twin` on the skeleton exit 1 without mutant text; `./tla check --all` on a scratch root holding only chapter 11: 136 of 136, including the overlay rule and both gate references (5 of 5 hand mutants, 1 of 1 killable systematic mutant, step 7 passing); `./tla facts --only 11`, `./tla gen`, `facts --check --only 11` and `gen --check` fresh
- [x] wrong answers: on a scratch root, each wrong answer from the review now fails: `03-ex3` with only the GAP markers deleted, `02-ex1` no-op and other-value deletes, `04-ex2` empty-keys-only move, `Store == a` and `Store == b`, `11-ai1` one replica's own entry, `11-ai2` the `CHOOSE` shadow, `mx` the `\E` claim, `01-ex1` "some key agrees" and `~busy => backup = primary`, `11-review` with `Failover` deleted, and gate mappings `reg <- None` (step 5, "revisit 11-02") and `reg <- mem`; both readings of the gate's second sentence pass the gate
- [x] framing: hook, 11-03 table row, gate step 7 and the 11-05 `LazyKV` fold now name their bounds or say they argue rather than check; milestone 5 asks for the bounds in `my-system/DECISIONS.md`; the CI suggestion in `11-ai2` is answered; site build: no chapter 11 errors or warnings
- [x] originality: new prose and models written for this course (`NoCrashKV`, `TwoCopyIntent`, `LoggedRelay`, the gate graders and the CONCEPTS examples: a cinema's seat holds, an order-event counter). Gate 11 was written independently of *Specifying Systems* chapter 5: it is a one-line write-back cache with a dirty bit, eviction and refill, graded through a learner mapping with `req` substituted by name, not chapter 5's write-through cache over a memory of many addresses; CONCEPTS now sends readers to chapter 5 after the gate
- [x] accessibility: the 11-04 lab now follows a fold in which the learner writes the shadow column in text; folds and tables are plain prose with headers
- [x] privacy: no personal data or absolute local paths in changed files; the 11-05 data-leakage line now matches §5.6 (customer data, credentials, unreleased specs, local models)
- [x] numbers: every count and verdict in lesson prose is a `{{fact}}`; CONCEPTS quotes `./tla` lines copied from `generated/out`
Notes: applies the four chapter 11 reviews (DECISIONS, chapter 11 review round 1, items 1 to 16). Fixed: course graders for every learner-written claim the reviewers broke; `@coverage` lists in the review; `ClockedKV`'s value-change guard and the "step-locked mapping" framing; the 11-05-ex1 answer moved out of `specs/`; formula-free hint 3s; the `04-ex2` fade; the 11-03 `:::lying` card (same-name substitution) and a run behind 11-02 COMMIT b; the 11-04 lab after the hand computation, wired to `filmstrip.js`; learner-runnable step-7 checks and a hidden witness on the shadow for both gates; gate M5 replaced and every mutant pointed at 03-05; hidden witnesses renamed to what they reach; COURSE TASK lines, wrapper-editing paragraphs and copyright lines in the AI items. Declined, with reasons: the `11-03-ex2` fade (DECISIONS item 7); deleting the 11-01 `close` band (the lint requires one, item 13); a gate README under 500 words by `wc` (the required table, item 14). Open for the integrator: AGENTS.md sentence for AI repair items, the chapter 03 AI README first line, the engine's step-7 `property ?`, and a filmstrip `mode` argument (open questions 1 to 4).

### 15-01, 15-02, 15-03, 15-04, 15-05 · Chapter 15 review round 1 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in `chapters/15-distrust-fluent-specs/` and its solutions run with `./tla check` on the pinned jar: 125 of 125 meet their `@expect` (80 outside `output/`, 45 under it; the two `Hidden.cfg` run only through `--gate`); `./tla check` exits 0 for 15-01 to 15-05, 15-review, 15-mx and 15-ai1 to 15-ai12; `./tla check --gate 15` and `--twin` on the skeletons exit 1 with no mutant text; with the references on a scratch copy both gates pass all steps (6/6 hand, 2/2 systematic mutants); `./tla facts --only 15`, then `facts --check --only 15` and `gen --check` fresh
- [x] wrong answers (scratch copy): Stretch: the course's two invariants, conservation alone, a one-way bench rule and a hard-coded stock each miss a goal; 15-03-ex1: `paid <= credit + entries`, the last-state rule and `entries <= paid` each miss a goal; 15-02-ex2: "some key" and "at least two keys" miss `MCVault.cfg`'s goal; 15-05-ex2: `attempts = MaxAttempts` and `attempts > 1` fail `MCWallet.gamed2.cfg`; 15-ai9: a one-record script gets "goal not met" on `MCClaimAsClaimed.cfg`; 15-review: `cache' = db` fails `FilledFromFetch`, a waiting writer leaves `WriteDuringFetch` unreached; twin: the two-conjunct `Safety` kills 5/6, the unfixed spec fails `OneParcelPerCourier`; 15-mx: a goal-stating `Fairness` still passes (declined fix, DECISIONS chapter 15 item 13)
- [x] framing: no "proves" or "guarantees"; the AGENTS.md note is described as lowering risk, not a control; the code-owners file is said to bind only with branch protection; site build has no chapter 15 lint errors or warnings; `prose-lint` clean for this scope; `ai-fixture-lint` reports only the intended `DESIGN.md` warning
- [x] originality: the warehouse Stretch, the new turnstile and vault mutants, `MCCacheFill`, the replay end-state check and the twin's new rules written for this course
- [x] accessibility: new tables unchanged; the course checklist is a numbered list inside a fold; the 15-ai8 fold is a plain `<details>` element
- [x] privacy: no absolute local paths or names in changed files; course-written files in `ai/9-false-alarm/` and the solution evidence overlays for `15-ai6` and `15-ai7` now carry the course-written untrusted banner; 15-02 restates the two safe-AI checklist items from 00-04 that matter here, naming no vendor
- [x] numbers: every new count in lesson prose is a `{{fact}}` or a word with no count; the README's chapter numbers carry `lint-allow: number`; the 15-ai9 answer no longer hand-types a trace length
Notes: applies the pedagogy, YouTube-expert, safety and TLA+-verification reviews of chapter 15. Every BLOCKER and MAJOR applied except tla-verify 1 (the proposed `Retransmit.broken.cfg` passes the honest fairness vacuously too; documented in the README instead) and with YouTube 11 declined as factually wrong for the pinned jar (DECISIONS chapter 15 items 12 and 13). Two fixes differ from the reviewer's wording because the wording did not reject the wrong answers: the turnstile's second mutant and the vault's broken model (item 11). Left to the integrator: gate fixtures outside the lint scope, `provenance.json` licences, `ai/TAXONOMY.md` (open questions 1, 4, 5). Unrelated failures seen during verification and not touched: chapter 07 site-lint errors and the chapter 02 `plausible-lie` snippets test.

### 06 review round 2 · Concurrency is interleaving · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every TLA+ claim checked with SANY/TLC on the pinned jar: all 77 cfgs under `chapters/06-concurrency-is-interleaving` and `solutions/chapters/06-concurrency-is-interleaving` outside `output/` meet their `@expect` except the two `Hidden.cfg` files, which only `--gate` runs; `./tla check 06-01` to `06-05`, `06-review`, `06-ai1`, `06-mx` exit 0; `--gate 06` and `--gate 06 --twin` exit 1 on the skeletons with no mutant named; each reference, laid over a scratch copy, passes all graded steps (6 of 6 hand mutants, 5 of 5 killable systematic mutants); `facts --only 06` writes every cfg with no failure, and `facts --check --only 06` and `gen --check` report fresh. Every wrong answer the TLA+ review named was rerun on a scratch root and now fails (stricter `MutualExclusion`, merged Peterson writes, primed `ClaimsHold`, incrementing `Read`, `TRUE` and `runs[j] <= 3` job-queue claims, payee debit, unguarded `BackOff`, `sold <= 2`, `picked <= 2`, `left >= 0`, `stock >= 0`); each solution, laid over the learner's folder, prints its `Done when:` line
- [x] framing: no "proves", "guarantees" or similar outside quoted or negated contexts (site lint on a scratch build: no chapter 06 errors or warnings); model answers now say "TLC found no violation of …" where they said "holds"; 06-04 tells the learner not to deploy Peterson or flag files
- [x] originality: written from scratch for this course
- [x] accessibility: unchanged structure; the new Peterson proof is a fold with a write-first question; the lab caption is within 40 words
- [x] privacy: no personal data, no absolute local paths in changed files
- [x] numbers: the review answer's hand-typed "three states" and "three-state trace" are gone; the removed `TurnMutex.safety` fact moved to CONCEPTS without a number; no new counts in prose
Notes: applies the pedagogy, video, safety and TLA+-verification reviews of chapter 06 (DECISIONS chapter 06, review round 2). Prose fixes: 06-01's `:::math` (non-stuttering steps), "visits every reachable state" instead of "explores every interleaving", the `Finished` sentence no longer answers 06-05's prediction, "many branches"; 06-03's coarse-to-fine claim limited to invariants on shared variables, the rule moved up, card 06-03-b; 06-04's z feedback, `BothWaiting`, n-process wording, card 06-04-b; 06-05's `:::tlc` and `:::math`, card 06-05-a, the COMMIT scope, the agent sentence. New prose-check wrappers: `MCNaiveMutexTrace`, `MCBankTransferTrace`. Safety item 5 declined: the solution `output/` cfgs exist.

### 16-01, 16-02, 16-03, 16-04, 16-05, 16-review, 16-ai1, 16-ai2, 16-gate, 16-gate-twin · Chapter 16 review round 1 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in `chapters/16-specifying-agentic-systems/` and its solutions run with `./tla check` on the pinned jar, all meeting their `@expect` or starter state except the two `Hidden.cfg` (graded through the gate runner); `./tla check 16-01` to `16-05`, `16-review`, `16-ai1` and `16-ai2` exit 0; `./tla --root <scratch> check --all` on a root holding only chapter 16 and its solutions: 147 of 147 checks, including the overlay rule and both gate references; skeleton gates exit 1 with no mutant text; with the references laid over a scratch copy both gates pass every step (5/5 hand, 2/2 killable systematic mutants); `./tla facts --only 16`, `facts --check --only 16` fresh; `./tla gen` and `gen --check` fresh; the seven `ToolEffects` lab files regenerated on a scratch root and `labs --check` fresh there
- [x] wrong answers, each on a scratch root and each failing at least one goal: 01-ex1 (answer never ends, either phase, inverted `IF`); 01-ex2 (`<>(phase = "merged")` in the spec, WF on the passing patch, SF on `RunTests`, SF on `phase' = "merged"`); 02-ex1 (unguarded, `phase # "done"`, `calls = Budget` in any phase); 02-ex2 (calls only, amounts only, has a grant, grants never shared, right invariant with one amount); 03-ex1 (constant keys 1 and 2, memory key); 04-ex2 (over tags, author implies tag, tag implies author); 05-ex1 (`status[t] # "done"`, `writes[t] = 0`, `k = 1`, `k > 0`); 05-ex2 (the lesson's "not done" mapping, no withdrawals, open-only, a mapping that never moves); 05-ex3 (check-then-spend guard with `Nat` types and no invariant in the cfg); mx (`<>answered`, weak fairness throughout); review (strong fairness on a well-formed reply); ai1 (a crash that wipes the network, a crash from `"confirmed"`); gate (starts approved with a no-op `Approve`)
- [x] framing: "verifies the harness" replaced by "checks a small model of the harness" (16-01, README); at-least-once and refinement claims corrected and bounded; the ai2 verdict separates correct claims from a shippable design; site build: no chapter 16 error or warning; `prose-lint`, `ai-fixture-lint` and `pii-scan` report nothing for chapter 16
- [x] originality: new models and prose written for this course (`FixLoop`, `PayApproval`, `InboxAgent`, `WorkQueue` and the cancellable board, `MCCautiousRouter`, the course MCs, the coding-agent plan-file example)
- [x] accessibility: no new tables; new lab variants carry text labels; folds and reveals unchanged in form
- [x] privacy: no absolute local paths, names or emails in either tree; IN YOUR EDITOR in 16-02 to 16-04 now says to keep own-system work in `my-system/` and out of third-party AI tools
- [x] numbers: CONCEPTS counts now go through `{{fact}}`; no hand-typed counts in lessons; number-commit bands lead `other` with the likeliest wrong answers (16-04 b: 3 and 5; 16-05 b: the full count)
Notes: applies the pedagogy, YouTube-expert, safety and TLA+-verification reviews of chapter 16 (DECISIONS, "Chapter 16 review round 1", items 14 to 21, open question 5). Fixed: all four Cores moved past the lesson or into a new domain, and the 16-05 Warm-up formula removed from the lesson; course checks for every reported wrong answer; gate and twin fairness on the agent's own actions with a give-up action and hidden witnesses; 16-02 recalls `12-04-b`; local tags `symmetry-ignored` and `blames-small-model`; `LabelsSound` and `MCCautiousRouter` back the 16-04 claims; lab labels plus `naive-crash` and `no-retry` variants; an optional own-agent item in 16-03 with a HINTS rubric. Declined: a separate `Fairness ==` gap in 16-mx (it would pass the honest answer vacuously too; a `ToolUp` world does the job), and removing the fenced `Accepts` from 05-ex2's starter (it is a fenced board; both READMEs say to do the Warm-up first). Site test `plausible-lie` (chapter 02 fixture) fails independently of this chapter.

### 07-01, 07-02, 07-03, 07-04, 07-05, 07-review, 07-ai1, 07-gate, 07-gate-twin · Chapter 07 review round 1 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: all 76 cfgs under `chapters/07-pluscal` and `solutions/chapters/07-pluscal` run one at a time with `./tla check` on the pinned jar: 74 meet their `@expect` (starters) or goal, and the two `Hidden.cfg` files give their known stand-alone parse error; `./tla check 07-01` to `07-05`, `07-review`, `07-ai1` and `07-mx` exit 0 (7, 7, 6, 10, 7, 2, 2 and 5 checks); `--gate 07` and `--gate 07 --twin` on the skeletons exit 1 with no mutant text; `pluscal-check --shard 07`: 59 modules, 57 translations match, 2 fail to translate as their cfgs expect; `./tla facts --only 07` and `./tla gen` rerun, `facts --check --only 07` and `gen --check` fresh
- [x] wrong answers: on a scratch copy, the new 07-01 Core's two right fixes pass and its four wrong fixes fail; the review's right fix passes both cfgs and two label-merging fixes fail; 07-ai1's right split meets both goals and three wait-deleting edits fail the course check; 07-04-ex2's leftover `Read` fails `TwoSteps`; each `TypeOK` missing one variable fails one 07-mx cfg; with the proposed engine change on a scratch build, both gate references pass 7/7 hand mutants, and the two weak `Safety` answers from the reviews fail on the new lost-job mutants
- [x] framing: no "proves" or "guarantees"; the AI repair, the review answer and 07-04 now say what the model assumes about atomicity and visibility that real hardware, caches and databases do not give; site build: no lint errors or warnings in chapter 07; `prose-lint` clean for this scope
- [x] originality: the release-pointer review, the capped transfer, the expense approval and the empty-hand desk are new and written for this course
- [x] accessibility: new folds and tables have plain prose and header rows; no meaning carried by colour
- [x] privacy: no absolute local paths, personal names or emails in changed files; `pii-scan` 0 errors
- [x] numbers: every new count in lesson prose is a `{{fact}}` (`BankTransferCapped trace_states`); new answer prose avoids hand-typed counts
Notes: applies the pedagogy, YouTube-expert, safety and TLA+-verification reviews of chapter 07 (DECISIONS, chapter 07 review round 1, items 1 to 13). Fixed: lost-job hand mutants `M6`/`M7` and `M4`'s wording (gate and twin); `TypeOK` as a gap with two hidden checks; the review moved to a release pipeline with a course-owned guard against merged writes; 07-01's commit a and Core rebuilt around a stuck `await`; the 07-ai1 guard; 07-04-ex2's shape check; 07-mx's third desk; every wording fix the YouTube review listed; the memory-model and isolation-level caveats; misconception tags `blocked-is-deadlock` and `branch-await-blocks-label`; hints. Declined: re-domaining the twin (AUTHORING names it) and lab data for versions A and C (one lab model per lesson). Still blocked: the gate engine fix in `scripts/Tla.java` (open question 1), without which neither gate reference passes step 4.

### Capstone essentials · review round 1 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: all 24 cfgs under `capstones/essentials` and `solutions/capstones/essentials` run one at a time with `./tla check` on the pinned jar: each meets its `@expect` (the two practice starters their starter outcome), and every passing cfg has full coverage and its witnesses reached; a scoped `./tla --root <copy> check --all` passes 30 of 30, including `@goal` against the solution's `@expect` and the overlay rule on four practice files. TLC facts relied on and verified on the jar first (§11.11): an invariant is checked in a state that breaks a `CONSTRAINT` (`MCResetLinks.frontier.cfg`). Scratch runs: the new `RaceHandled` is unreachable on the agent's spec under `OneTabAtATime` and under a constraint on waiting or checked tabs; the `Init` survivor on `issued` no longer reaches `NewestLinkWorks`; the learner's `my-system/handoff/` commands give `violation AtMostOnce`
- [x] wrong answers: on a scratch root, the practice reference prints "goal met: pass" for both cfgs; an acknowledge-without-credit handler with weak properties fails both on `BothSettled`; strong fairness on `Pay` still passes, which is why "Done when" names it
- [x] framing: no "proves", "guarantees", "exactly-once" or "bug-free" outside the rubric's list of banned claims; `lint-allow: proves` in `capstones/essentials/RUBRIC.md` is justified here: the evidence cap lists the banned words so learners can search their memo for them. Constraints come with their warning (example `DECISIONS.md`, the template, `PROPERTIES.md`)
- [x] originality: all new text, specs and probes written for this course
- [x] accessibility: plain Markdown, header rows on every new table; the capstone page builds with no finding in this folder
- [x] privacy: no personal data, no absolute local paths; `pii-scan` clean; the brief's handoff step carries the safe-AI checklist at the point of use
- [x] numbers: no counts in any Markdown file of this scope (the memo's two `model check:` lines are gone); `prose-lint` reports nothing here once this entry exists; `./tla facts --only capstones/essentials`, then `facts --check --only capstones/essentials` fresh (24 cfgs); `./tla gen` up to date
Notes: DECISIONS, "Capstone essentials builder: review round 1", items 1 to 10 and two open questions. The suggested `BothInFlight` witness was not used: it would be reported reached under the agent's constraint (item 1).

### Capstone agent-orchestrator · The agent orchestrator, review round 1 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [ ] semantics: all 31 cfgs in scope run one by one with `./tla check`: 30 meet their `@expect` (7 starter, 23 solution, including 13 `MCMutants.*.cfg` cells and 6 trace verdicts), and `Hidden.cfg` reports its known stand-alone parse error; a scoped `./tla --root <copy> check --all` passes 44 of 44; in the scratch gate harness the reference passes all seven steps (10/10 hand mutants, 3/3 killable systematic mutants) and the skeleton fails with no mutant text; the reference filled into the starter prints "goal met" on all three trace cfgs. Unchecked because CI still has no capstone grader: the capstone is release-gated on it (DECISIONS, review round 1, open question 1)
- [x] wrong answers: a loose `Cancel` fails hidden `CancelForAReason`; three wrong trace matchers each fail a starter trace cfg; four planted spec mistakes give the records `impl/ANSWER.md` lists
- [x] framing: passes are "no violation found"; the simulator is not offered as evidence about the production tool; hand sweeps reworded as reruns, without totals
- [x] originality: all new text, specs, mutants and logs written for this course; the handoff stays curated
- [x] accessibility: plain Markdown with header rows on every table; the page is not built while `site/course.json` lacks this capstone
- [x] privacy: no personal data or absolute local paths; `pii-scan` clean for this scope; README carries the safe-AI checklist at the handoff
- [x] numbers: record numbers in the model answers are cfg `@expect` lines, marked `lint-allow: number` where the lint asks; `prose-lint`, `ai-fixture-lint` and `python-lint.py` report nothing here; `spdx-check` warns on eight NDJSON and JSON files (NOTICE, open question 5); `./tla facts --only capstones/agent-orchestrator` (30 cfgs, `facts --check` fresh) and `./tla gen` up to date
Notes: DECISIONS, "Capstone agent-orchestrator builder: review round 1", items 1 to 15 and six open questions. Semantics stays unticked until the capstone grader exists.

### 12-01 to 12-06, 12-review, 12-ai1, 12-mx, 12-gate, 12-gate-twin · Chapter 12 review round 1 (pedagogy, YouTube, safety, tla-verify) · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in `chapters/12-state-space-and-evidence/` and its solutions run one by one with `./tla check` on the pinned jar, all meeting their `@expect` or starter state except the two `Hidden.cfg` (graded through the gate runner); `./tla check 12-01` to `12-06`, `12-review` and `12-ai1` exit 0; `./tla check --gate 12` and `--twin` exit 1 on the skeletons with no mutant named; on a scratch copy with the references in place both gates pass (6/6 and 4/4 hand mutants, 1/1 killable systematic each). 12-01's loop now checks invariants only on new fingerprints, and 12-03's fold points back to it. New claims are backed by committed models: `AuditedCommit.offpath.cfg` (invariants are checked past an action constraint), `MCPetersonInductive.sim.cfg` with `SampledWeakInit` (`RandomSubset` samples function sets; verified on the jar).
- [x] wrong answers, each on a scratch copy and each failing at least one goal: gate (`CONSTRAINT events <= 9`; a cap of six with symmetry; a view without symmetry; `<< pc, server >>` with symmetry; view, symmetry and a cap of four; a narrowed `GradeInit` with a widened bound; a widened bound alone), twin (cap of five; cap of four with symmetry; cap of three with symmetry; view only; widened bound); 01-ex1 (`FairSpec == Spec /\ <>AllDecided`); 02-ex1 (`<< part, coord >>`); 05-ex3 (the cfg left as an ordinary check of `Spec`); 12-mx (`w = CHOOSE v \in Workers : TRUE`, `\A v \in Workers : holding[v] = None`); 12-review (the `LearnAbort` guard, caught when the learner's cfg checks `OneDecision`, and named in the answer when it does not).
- [x] framing: no lint for `symmetry-liveness` is claimed; seeded simulation is "the same behaviors again", with the observed count drift stated; the TLAPS callout names omitted steps, the module's ASSUME and prover soundness; the one-step check's cost is the number of typed states; "a view is safe when", not "exactly when"; the gate says what it checks and what it cannot; site build: no chapter 12 error or warning
- [x] originality: all new text, witnesses and cfgs written for this course. Correction to the 12-06 entry above: `HourClock` follows the first example of *Specifying Systems* in name and theorem shape, two-phase commit is from Gray (1978) and Peterson's algorithm from Peterson (1981); the chapter README now has a "Further reading" line and CONCEPTS cites each source
- [x] accessibility: no new tables or images; folds and reveals unchanged in form; renamed exercise titles are plain text
- [x] privacy: no absolute local paths, names or emails in either tree
- [x] numbers: run sizes in 12-04 name the `@simulate` parameters (`num=1000`, `depth=40`) and `Participants`; the 12-03 orbit count sits under the existing derivation marker; every new count goes through `{{fact}}` (`AuditedCommit.offpath trace_states`)
Notes: applies the four reviews of chapter 12; DECISIONS, "Chapter 12 builder: review round 1", items 1 to 10 and seven open questions. `./tla facts --only 12` and `./tla gen` were run; `facts --check --only 12` still reports `MCPetersonInductive.sim` and the `04-ex1` solution stale (first section, open question 4). Lab data for chapter 12 is stale and course-wide (open question 6).

### 09-01, 09-02, 09-03, 09-04, 09-05, 09-review, 09-ai1, 09-gate, 09-gate-twin · Chapter 09 review round 1 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: on the real tree, every cfg in `chapters/09-eventually/` and `solutions/chapters/09-eventually/` meets its `@expect` except the two `Hidden.cfg` files, which run only through `--gate` (144 cfgs); `./tla check 09-01`, `09-02`, `09-03`, `09-04`, `09-05`, `09-review`, `09-ai1` and `09-mx` exit 0 (12, 14, 9, 6, 24, 4, 5 and 2 checks); `./tla check --gate 09` and `--twin` on the skeletons exit 1 and name no mutant; `./tla check --all` on a scratch root holding only chapter 09 and its solutions: 217 of 217 (overlay rule, `@goal` against solution `@expect`, both gate references with 7 of 7 hand mutants). Wrong-answer walk on a scratch root, each wrong answer now failing a named cfg: every case in the pedagogy and TLA+-verification reviews (09-01-ex2, 09-02-ex1, 09-02-ex2, 09-03-ex2, 09-04-ex2, 09-05-ex1, 09-05-ex2, 09-05-ex3, 09-review, 09-ai1, gate and twin `Liveness` over `calls`/`tickets`), plus `launched => ~holding`, `<>(stage = "dry")`, `(stage = "wash") ~> (stage = "drain")` and a `Lose` with a bound but no count; the reference answers and the alternatives `[](P => <>Q)`, `\A t : <>(status[t] = "assigned")` and `printed = Pages` still pass. Right answers with the `\* GAP` marker left in exit 1 in every exercise, with misleading per-cfg messages (DECISIONS, chapter 09, open question 3). The courier's goal-assuming `Spec` cannot be told apart by any run (DECISIONS item 12)
- [x] framing: "guarantee" removed from `ANSWER.md`; the dispatcher header now says what TLC found with three tickets; no "proves" or "guarantees" outside the AI's quoted claim
- [x] originality: new broken models, prose and mutants written for this course
- [x] accessibility: plain markdown; `node site/build.mjs` (scratch `--out`) reports nothing for chapter 09, and the 09-01 page references `lasso.js` and its committed data
- [x] privacy: no absolute local paths, names or emails in changed files; `pii-scan.mjs`, `spdx-check.mjs`, `headers-check.mjs`, `gap-check.mjs` and `ai-fixture-lint.mjs` report nothing for chapter 09 beyond the known `provenance.json` warning
- [x] numbers: `prose-lint.mjs` reports no chapter 09 finding (four pre-existing ones fixed); CONCEPTS' hand-typed counts are now `{{fact}}`s, which corrects the 09-01 entry's "every count and verdict comes from generated facts"; `./tla facts --only 09` (142 cfgs) and `./tla facts --check --only 09` fresh; `./tla gen` up to date
Notes: applies the pedagogy, YouTube-expert, safety and TLA+-verification reviews; DECISIONS, "Chapter 09 builder", items 9 to 15 and open questions 1 and 3 to 5. Fixed: every MAJOR (graders in five Cores, the Stretch, the review, the AI item and both gates; the stretch's step 5 and its answer; the §3.2 fade deviation recorded; the lasso, prefix-judge, one-behavior, `ENABLED`, no-liveness and dishwasher-requirement corrections; CONCEPTS facts) and the MINORs on 09-02 PRACTICE, CONCEPTS' `~>`, hint 3s, the AI thread in 09-05 and 09-01, gate mutant lessons, `CHECK_DEADLOCK FALSE` comments, the review banner, the dispatcher header, gate hint 3, quote sources, "three changes of state", fairness and reachability, deadlock-before-liveness, finite models, bounded loss. Declined with reasons (item 13): a `MaxLosses = 0` cfg, stronger starter witnesses, a check against `PROPERTY` in the 09-03-ex1 safety cfg. Recall ids unchanged (`01-03-a`, `01-03-b`, `03-02-a`, `03-03-a`, `03-05-a`, `03-05-b`, `00-03-b` and the chapter's own `09-NN-a/b`).

### drills/reps · Idiom reps, review round 1 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in `drills/` and `solutions/drills/` checked one by one with `./tla check`: 55 of 59 meet their outcome, the other four being the drill `Hidden.cfg` files, which run only through the gate runner; `check --all` on a scratch root holding only `drills/` and `solutions/drills/`: 106 of 106. Wrong answers rerun on scratch copies: rep-03 `riding \in 0..Slots` (grader violated), `[Platforms -> Nat]` (first cfg passes), `0..(Slots - 1)` (grader violated), `FALSE` (TLC error); rep-04 "no two on the track", "nobody on the track" and `pos[a] = "track" => pos[b] # "clear"` (grader violated); rep-12 without the `if` (declined cfg violated) and with the payment deleted (two-till cfg passes, witnesses not reached); rep-07 starter and solution without `CHECK_DEADLOCK FALSE` (coverage gap `Answer`; pass)
- [x] framing: no "proves" or "guarantees"; passes worded as "must pass" or "no violation"
- [x] originality: new graders and prose written for this course
- [x] accessibility: plain Markdown; the rep table keeps its header row
- [x] privacy: no names, emails, URLs or absolute paths in scope (searched)
- [x] numbers: no TLC counts in rep prose; `prose-lint.mjs` reports nothing for `drills/`; `./tla facts --only drills` (55 cfgs) and `facts --check --only drills` fresh; `./tla gen` up to date
Notes: DECISIONS, "Drills builder: review round 1", items 8 to 10 and open questions 4 to 6.

### D1 · The canal lock (and D1 twin · The airlock), review round 1 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: starters meet `error is not assigned a value` and `error Init is false`. Graded as a gate on a scratch root: all steps pass, 50 distinct states, 9/9 hand and 10/10 killable systematic mutants, for D1 and the twin; skeletons exit 1 with no mutant text. Wrong answers seen to fail: `CloseLower` without its guard under strong fairness (`HiddenOrderCloseLower`, `revisit 02-01`), unguarded `OpenLower`, `Fill`, `Drain` (`HiddenOrderFill`), "some boat gets up" (Mutant 7 survives), `<>(pos[CHOOSE b \in Boats : TRUE] = "above")` (Mutant 9 survives), the twin's second `CHOOSE`n crew member (Mutant 8 survives). Still passing, logged: a `Spec` that assumes its promise (DECISIONS open question 2)
- [x] framing: the airlock says it is a teaching model; no "proves" or "guarantees"
- [x] originality: as drills/reps
- [x] accessibility: as drills/reps
- [x] privacy: as drills/reps
- [ ] numbers: the README names the grader's constants only. Blocking item: `./tla check --drill 1` does not exist yet (open question 1)
Notes: no hints, by design. `EXPLAIN.md` added for D1 and the twin.

### D2 · One hosepipe (and D2 twin · One soldering iron), review round 1 · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: starters meet `error is not assigned a value` (`Hosepipe.cfg`, `SolderingIron.cfg`) and `error Init is false` (the properties cfg and the `MC` ceiling cfg). Solution cfgs pass, the ceiling cfgs included. Graded as a gate on a scratch root: all seven steps pass, 160 distinct states, 8/8 hand and 2/2 killable systematic mutants, refinement ok, for D2 and the twin; skeletons exit 1 with no mutant text. Wrong answers seen to fail: `Liveness` for plot 0, 1 or 3 only (Mutants 8; 7 and 8; 7 survive; same for the twin's benches), a wrap hard-coded for three plots (`HiddenHoseGoesToTheNextPlot`), `Want` blocked at the hose's plot (`HiddenGardenersAreFree`), `WF_vars(Next)` (step 3 `?`, step 7 `RefLiveness`), no fairness on `Receive` (twin: `HiddenNobodyWaitsForever`), `turn <- {}` and `lent <- {}` (`HiddenMappingSeesTheTurn`, `HiddenMappingSeesTheLoan`), weak fairness on `Want` or `Need` (ceiling: `property Spec`). Still passing, logged: weak fairness on `GiveUp` (harmless, argued in `EXPLAIN.md`) and a `Spec` that assumes its promise (open question 2)
- [x] framing: a pass is described as no violation in the grader's model (`N` = 4)
- [x] originality: the repair café domain and every new file written for this course; domain nouns searched across chapters, checkpoints, capstones and labs (DECISIONS item 1)
- [x] accessibility: as drills/reps
- [x] privacy: as drills/reps
- [ ] numbers: as D1; `./tla check --drill 2` does not exist yet
Notes: the microphone primary is retired (it repeated lesson 10-03-ex1); the hosepipe is the primary and the soldering iron the new twin. `GateRef.tla` is the society's rota and the host's clipboard. `EXPLAIN.md` added for both.

### Capstone job-queue-with-leases · review round 2 (pedagogy, youtube, safety, tla-verify) · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [ ] semantics: every cfg in scope run with `./tla check` on the pinned jar: 28 of 29 meet their `@expect` or starter outcome (11 starter, 18 solution), with full coverage and both witnesses on every model-checking pass; the 29th is `Hidden.cfg`, which only the grader runs (it fails to parse standalone, as chapter 03's does). A scoped `./tla --root <copy> check --all` passes 42 of 42 (cfgs, `@goal` against the solution's `@expect` for the six new calibration cfgs, overlay rule on four files). The starter with every GAP filled from the reference prints "goal met" for every cfg. Unchecked because CI still has no capstone grader (DECISIONS, this capstone, open question 1): the README's interim recipe, run verbatim, fails the starter with no mutant text, and with the reference laid over it passes all seven steps (476 distinct states, 8/8 hand and 3/3 killable systematic mutants, `Ref!Spec`). Wrong answers on that harness: `Safety` without clause 1, 2 or 3, without 1 and 3, or without 3 with clause 4 at `>=`, each fails step 3 at the probe for that requirement; without clause 5 names Mutant 7 and 14-06; a spec that accepts a stale ack once the latest holder is gone fails `DoneOnlyByLatestAck`; an unsatisfiable fairness still passes (open question 5). Four wrong TraceSpecs each miss a calibration goal; with `Holds` loosened, agent seed 26 is still rejected at entry 6 and the receipt calibration log is accepted. `./tla validate` through the new agent shim reproduces both agent logs; `sim.py` reproduces all four A and B logs record for record. `./tla facts --only capstones/job-queue-with-leases` then `facts --check` fresh; `./tla gen` up to date
- [x] framing: no "proves", "guarantees" or "exactly-once" in scope prose (the `RanTwice` comment now says "marked done once"); A is "one with no bug known to the course"; the memo says "found no violation of `Ref!Spec` or `Ref!Liveness` in that same model" and "five safety promises … under the three fairness assumptions"; clause 5 is described as a stand-in that the requirement implies, not the reverse
- [x] originality: every new file (`HINTS.md`, `GIVEN-CONTRACT.md`, the agent shim, calibration logs and cfgs, M8) written for this course
- [x] accessibility: plain Markdown with header rows on every table; `node site/build.mjs --out <scratch>` reports nothing for this folder; README links resolve
- [x] privacy: no personal data or absolute local paths (the README recipe uses `mktemp -d`); `pii-scan` and `name-denylist-scan` clean
- [x] numbers: the rendered README has no counts near state or step words; `prose-lint`, `gap-check`, `ai-fixture-lint`, `headers-check` and `python-lint.py` report nothing in this scope; the `spdx-check` warnings on `.ndjson` and `provenance.json` (now fourteen, with the calibration logs) are open question 2
Notes: DECISIONS, "Capstone job-queue-with-leases builder", review round 2, items 14 to 26 and open questions 4 to 7. Semantics stays unticked until the capstone grader exists and CI runs the hidden checks and mutants.

### Chapter 14 · Specs meet code, review round 1 (pedagogy, youtube, safety, tla-verify) · 2026-11-28 · builder agent
Commit: (filled in when committed)
- [x] semantics: all 127 cfgs in scope run with `./tla check` on the pinned jar: 125 meet their `@expect` or starter outcome; the two gate `Hidden.cfg` files fail standalone by design, as chapter 03's do. `./tla check` exits 0 for lessons 14-01 to 14-06, 14-review, 14-ai1, 14-mx and all 13 exercises; both gate skeletons exit 1 with no mutant text. A scoped `./tla --root <copy> check --all` (chapter 14 only) passes 210 of 210: cfgs, solution goals, the overlay rule, and both gate references through all six steps. Wrong answers seen to fail on scratch roots: every one the tla-verify review listed (gates, 14-01-ex1, 14-03-ex1, 14-03-ex2, 14-04-ex1, 14-05-ex1, 14-05-ex2, 14-05-ex3, 14-mx), plus `Pick` or `Move` adopting the logged `left`, `Arrive` adopting `free`, a one-level `Safety` on the twin, and a guessing commit with no auxiliary variable. `./tla validate lease_d --seed 5` rejects at entry 13; every existing fixture regenerates byte-identical from `sim.py`
- [x] framing: no "proves" or "guarantees"; the "no safety property catches it" claim is narrowed to `LeaseKVProps`; the engine's Python check is called a lint, not a sandbox; "cannot quietly weaken" names the owner protection it needs; the hook says "suppose TLC found no violation in your spec's model"
- [x] originality: `lease_d.py`, the redesigned gate logs, the new hand-written logs, test specs and the connection-pool example were written for this course
- [x] accessibility: plain Markdown with header rows on every new table; `node site/build.mjs` reports 0 errors and 0 warnings
- [x] privacy: no absolute paths, personal names or emails in scope; milestone 7 now warns against logging credentials, tokens or personal data and against committing real logs
- [x] numbers: `./tla facts --only 14` (125 cfgs, fresh) and `./tla gen` (fresh); `prose-lint`, `gap-check`, `ai-fixture-lint` and `python-lint.py` report nothing in scope; the `spdx-check` warnings on `.ndjson` and `provenance.json` are DECISIONS open question 5 of this round
Notes: DECISIONS, "Chapter 14 builder: review round 1", items 1 to 13 and open questions 1 to 5. The gates now grade every matcher clause and both bins through instance probes in `Hidden.tla`, because the engine runs one hidden replay per gate (open question 1). Declined in part: an "off by one" number band (the label is site-wide) and a multi-line "Done when" (the site lint requires one goal line); a Safety-judged mutant on `Pick` (graded by a probe instead). Recall ids unchanged (`04-02-a`, `11-02-a`, `06-03-b`, `03-03-b`, `05-03-b`, `03-02-a`, `12-04-a`, `06-01-b`, `13-04-b`, `09-01-a`, `11-05-b`, and the chapter's own `14-01-a` to `14-06-b`).

### Capstone sharded-kv · review round 1 (pedagogy, youtube, safety, tla-verify) · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [ ] semantics: every cfg in scope run with `./tla check` on the pinned jar: 24 of 24 meet their `@expect` (7 starter in starter state, 17 solution; `Hidden.cfg` runs only inside the grader); a scoped `./tla --root <copy> check --all` passes 37 of 37; a learner copy with the reference spliced into the GAPs prints "goal met" for all seven starter cfgs, and every README `./tla validate` command (four logs, `shardkv_b --seed 7`, the agent's code on seeds 9, 24 and 3) gives the verdict the reference memo quotes, with no `--spec`; the capstone laid out as a checkpoint in a scratch root at `MaxMoves = 3`: the reference passes all seven steps (8/8 hand mutants, 1/1 killable systematic mutant), the starter fails with no mutant named, a version-blind `Install` fails `FrozenWhileMoving` and a version-blind mapping fails step 7; wrong answers in learner copies fail where DECISIONS (review round 1, items 4 and 5) says; per-clause probe runs against every hand mutant give the kill table in the reference `PROPERTIES.md`; `./tla facts --only capstones/sharded-kv` then `facts --check` fresh, `./tla gen` and `gen --check` fresh. Unticked because the engine still has no capstone grader
- [x] framing: README, BRIEF and RUBRIC call the grader planned and say what runs today; no "proves" or "guarantees"; the reference memo uses the long, true sentence at three moves, says the atomic liveness is not separate evidence, and examines every "tested" claim in the agent's message; witness limits and the `MaxMoves` argument are in the reference `DECISIONS.md`
- [x] originality: the proposals, the new mutant, the probe module, the logs and all prose written for this course
- [x] accessibility: plain Markdown with header rows on every new table; `node site/build.mjs` reports no error or warning in this scope
- [x] privacy: no absolute paths, personal names or emails in scope; `pii-scan` clean; team code is now bannered "Canned implementation", agent code "Canned AI output"
- [x] numbers: entry numbers left in the reference memo and contract are pinned by solution cfgs (`at=19`, `at=10`, `at=17`) or name a seed; later events are described without entry numbers; `prose-lint`, `ai-fixture-lint`, `gap-check`, `headers-check`, `front-matter` and `python-lint.py` report nothing in scope; ten `spdx-check` warnings (`.ndjson`, `provenance.json`) are course-wide (DECISIONS open question 2)
Notes: DECISIONS, "Capstone sharded-kv builder: review round 1", items 1 to 12 and open questions 1 to 3. Recall cards, misconception tags and lab variants: none used, as before.

### Chapter 01 · States, steps, behaviors, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [ ] semantics: not re-run this round. The shell could not start (the temporary-file volume was out of inodes), so no `./tla check`, `facts`, `gen` or lint ran after these edits. No spec or cfg changed. New claims rest on auditors' TLC runs: a SetCode allowed while closed, or an Open still at `2-0-1`, reaches every combination of the Core lock; a Cancel from queued or printing gives the same states and arrows as the reference; a mistyped Stretch code gives the same states and steps
- [x] framing: HINTS 01-01 no longer says a button that works only while closed reaches fewer states (it reaches all of them); HINTS 01-03 credits stuttering, not only the jam loop; the two-mesh claim is narrowed to specs made only of an initial condition and actions (lesson 04 math block, card 01-04-a, CONCEPTS); a deadlock is described as an error, not a warning; the README says the logic under TLA+ rests on the four ideas
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; every fold, commit and card keeps its shape
- [x] privacy: no absolute paths, names or emails added
- [ ] numbers: CONCEPTS no longer hand-copies TLC count lines; new counts in lessons 01-04 use `{{fact … generated}}`. Unticked until `./tla facts --only 01`, `./tla gen` (01-03 commit choice w changed, so `PREDICT.md` and `PREDICT-ANSWERS.md` need regenerating), `prose-lint` and the length budgets are re-run
Notes: the Cores and the Stretch now name step checks wherever a count cannot catch a likely mistake (01-01, 01-03, 01-04). Declined: separate check ids for the Core twins (engine change; every lesson warns to do the Core first, and 01-03 now does too); a `WalkOnlyOnRed` invariant (the prose claims only what `NoWalkOnGreen` checks, and a new invariant needs a TLC run); section numbers for the *Specifying Systems* citations (not checkable offline). Out of scope: `site/assets/course.js` marks a "close" number answer as right, and the 01-02 close band cannot be reached with a whole number.

### Chapter 03 · Meet TLC, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [ ] semantics: not re-run this round. The shell could not start (the temporary-file volume was out of inodes), so no `./tla check`, `facts`, `gen` or lint ran after these edits. No action, invariant, cfg directive or header changed: edits are prose, `.tla` comments and one cfg comment. New claims rest on auditors' TLC runs: a no-op or all-or-nothing `PourBigIntoSmall` passes 03-01-ex2; `big # 6` passes both 03-02-ex1 cfgs; a too-narrow `FillBig` guard passes 03-03-ex1; a wrong-jug or two-cup spill meets 03-04-ex2's goal; a `TypeOK` without a `temp` conjunct meets 03-05-ex1's goal; 03-05-ex2 passes with g1's marker deleted and nothing added; 03-05-ex3 passes an unsafe `OpenDoor` when the cfg omits `DoorInterlock`; both gates pass a `Dispense`/`PrintTicket` that keeps the credit, and the main gate a `Safety` with the price hard-coded
- [x] framing: coverage is described as "TLC computed a successor from the action" (an unchanged step counts), not "the action did something" (03-03, CONCEPTS); the 03-04 count from `EmptyOrFull` is an upper bound that the 4/6 Warm-up does not reach; "most common way a model passes" and the unsourced "came later than the book" are gone; `TLCGet("level")` is defined for invariants, with zero during `Init`; the state-predicate definition no longer requires variables; the witness recipe names `CHECK_DEADLOCK FALSE`; `CHECK_DEADLOCK FALSE` is called blunt, with a stuttering `Done` disjunct as the sharper fix; the Bachet citation drops the unconfirmed 1612 date and cites MacTutor; READMEs now say what each check does not catch instead of promising output lines the starter run does not print
- [x] originality: all edits written for this course
- [x] accessibility: the lint-allow comment that split the README's lesson table is gone (the cell now says "five"); every fold, commit and card keeps its shape
- [x] privacy: no absolute paths, personal names or emails added
- [ ] numbers: unticked until `./tla facts --only 03`, `./tla gen` (choices of 03-03 b and 03-05 a reordered, band text of 03-02 b and feedback of 03-05 a changed, so `PREDICT.md` and `PREDICT-ANSWERS.md` need regenerating), `prose-lint`, `ai-fixture-lint`, `pii-scan` and the length budgets are re-run
Notes: deferred until TLC can run, because a grader that has never been run is not evidence: course graders for 03-01-ex2 (step check against the reference pour), 03-02-ex1 (claim compared over every `TypeOK` pair), 03-03-ex1, 03-04-ex2, 03-05-ex1 (out-of-type `temp` mutant), 03-05-ex3 and 03-ai1 (`MCLiftDoor` model where the door opens only at floor 1), and gate checks for the credit and a second `Price`; each gap is disclosed in its README meanwhile (03-ai1 is not, as its folder is a fixture). Declined: the `IceMaker` `BinSize` comment (a teammate's fixture in `review/`, weak in voice); the 03-05-ex1 step 1 premise (the step asks for the last state, which `--full` shows and the default trace does not repeat). Out of scope (engine or site): coverage counts stuttering successors; starter runs print no coverage or witness lines; an initial-state deadlock is worded "an initial state violates it"; mutation 5 adds `x' = x` for a variable the action already assigns; I/O failures in mutant runs are discarded as parse errors (0/0 killable passes); `./tla check <dir>` runs `Hidden.cfg`; the 03-02 b close band cannot be reached with a whole number.

### Chapter 02 · Actions are formulas, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [ ] semantics: not re-run this round. The shell could not start (the temporary-file volume was full), so no `./tla check`, `facts`, `gen` or lint ran after these edits. Checks were strengthened, never weakened, each verified only by enumerating the small state space by hand: `OneMinuteAtATime` (EggTimer, both copies) now allows the wind-back to 3 only from 0; `OneCarAtATime` (CarPark, both copies) adds `cars' > cars => barrier = "up"`; new invariant `CanLeave` in both `CarPark.cfg`s; new solution models `CarParkCountGuard` (`@expect: violation OneCarAtATime`) and `CarParkLastCarStays` (`@expect: violation CanLeave`) back the new EXPLAIN claims. Their `@expect` lines are unverified until `./tla check 02-04-ex3` and `./tla check solutions/chapters/02-actions-are-formulas/exercises/04-ex3-car-park` run
- [x] framing: the producer/test rule now matches TLC (it looks inside `\/`, `\E`, `IF` and `=>`; `UNCHANGED x` produces), with `ImpliedClock` as the evidence; "TLC is not random" is limited to its default mode (chapter 12 uses `-simulate`); "nondeterminism lives where guards overlap" is limited to the crossing; the DialLock count is explained by jammed wheels, not by the code alone; "not completely specified" names the action only when `Next` has several; frequency claims about models and "every programming language" are gone; `:=` is described as an undefined operator symbol, `!=` as not TLA+; "midnight" and "1 in the morning" are gone (the model abstracts morning away); the chapter 10 promise about the alarm is cut; witness comments no longer claim the `ElevenOClock` witness catches a jumping `Tick`; `LooseAlarm`/`ForgetfulAlarm` no longer describe a witness their cfgs do not use
- [x] originality: all edits written for this course
- [x] accessibility: no structure changed; the duplicate `PositiveFirst`/`PositiveSecond` run in 02-04 LAB is cut (the tlc box still names both)
- [x] privacy: no absolute paths, personal names or emails added
- [ ] numbers: unticked until `./tla facts --only 02`, `./tla gen` (02-01 a and 02-03 a feedback changed, so `PREDICT-ANSWERS.md` needs regenerating), `prose-lint`, `ai-fixture-lint`, `pii-scan` and the length budgets are re-run. No `{{fact}}` was added or removed
Notes: the 02-ai1 provenance class is now shown in the chapter README and lesson 02-04. Disclosed instead of graded, deferred until TLC can run: 02-01-ex2 passes answers that hard-code the total of 3 (README says so; HINTS no longer claims every primed read breaks it); 02-02-ex2 passes an over-guarded `Pour` (README says so). Declined: moving 02-ai1's front matter (AUTHORING §7.10 requires it in the README); the `Scoreboard` wrap-around answer (contrived, and the gap asks to keep both conjuncts); removing the one-line "goal not met" sentence from each README (course-wide template). Out of scope (engine): SANY parse errors are reported at 0:0; an initial-state deadlock is worded "an initial state violates it"; "(1 steps)".

### Chapter 00 · The bug your tests won't find, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [ ] semantics: not re-run this round. The shell could not start (the temporary-file volume was full), so no `./tla check`, `facts`, `gen` or lint ran after these edits. No action, invariant, constant or cfg directive changed; the only cfg edit is a comment in `ai/1-agent-transfer/Transfer.cfg`. Checked by reading instead: the saved raw log for `specs/Transfer` has `@!@!@STARTMSG 2110:1` and no "Error:" (`scripts/Tla.java` runs TLC with `-tool`); `resolveLesson` derives a lesson's cfgs from its `:::expected`, `{{fact|output|trace}}`, `lab_model` and `model=` keys, so `./tla check 00-01` now runs only `Transfer.explore`; the golden trace for `ai/1-agent-transfer/Transfer` exists for the new `{{trace}}`; the progress page's calibration covers only the final third of lessons (`site/assets/course.js`); killable mutants are those the reference kills (§8.4). The three-transfer rule was derived (each write is a stale copy minus one amount, so the final balance is 100 minus the debits on the read-from chain of the last write) and checked by hand against the auditors' counterexample
- [x] framing: "TLC's raw log prints both after Error:" removed from 00-03 (feedback, card) and CONCEPTS, replaced in IN YOUR EDITOR by the severity mark the log really carries; 00-04 no longer embeds the committed-mode output under "You should see" (it states the starter-state line and shows the trace); the three-transfer Stretch rule rewritten on the read-from chain; 00-02 reveal b no longer sets 20 leaves against more distinct states as if fewer; rarity is put on the width of the window, on one core or several; the Debit contrast in 00-03 and the 00-03 model answer no longer suggest that subtracting from the current balance fixes the Python; hint 3 admits a conditional update; the 1979 citation moved to 00-02 and the "TLA+ itself describes concurrency as interleaving" claim narrowed; invented claims about what engineers think, unsupported "flaky tests get rerun", "often none" and filler sentences cut; quotes of the agent's message are now verbatim; the solution's `transfer.py` no longer says its model is "exactly this design"
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; every commit keeps feedback for each choice (00-03 a gains feedback for its right answer)
- [x] privacy: no absolute paths, personal names or emails added
- [ ] numbers: one new derived count (4 distinct final states, 00-02 reveal b and CONCEPTS) carries a lint-allow. Unticked until `./tla facts --only 00`, `./tla gen` (choices of 00-01 a, 00-01 b, 00-03 a and 00-04 b reordered, so the eight right answers now sit at w once, x three times, y three times and z once, instead of y six times and z twice; 00-04 b distractor and several feedback texts changed; cards 00-02-b and 00-03-b changed; so `PREDICT.md`, `PREDICT-ANSWERS.md` and `drills/CARDS.md` need regenerating), `prose-lint`, `ai-fixture-lint`, `pii-scan` and the length budgets are re-run
Notes: deferred until TLC can run: an end-state `Conserved` invariant for the solution's `Transfer.cfg` (a broken fix with `paid' = paid` passes every current check; `LostUpdate` is defined but unused), with `ANSWER.md` updated to name it. Declined: rewriting 00-01 b's "suite is large" distractor (it tests the "counting tests instead of situations" mistake CONCEPTS names); the 00-04 warm-up cut (it applies the policy to cases, which the checklist does not); the chapter README's web URL (the site path is fixed by AUTHORING §1, deployment is a launch task). Out of scope (engine): `./tla facts` renders `@goal` cfgs (AI items, reviews) in committed mode, so `generated/out` shows "expected outcome met" where the learner's terminal shows "starter state"; chapter 15 embeds AI-item outputs the same way. A TLC error's verdict line keeps only the first line of TLC's message. `./tla check 00-04` labels the AI cfg by path and prints no `hints:` line, where `./tla check 00-ai1` does.

### CP1 · Checkpoint after chapter 04, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [ ] semantics: not re-run this round. The shell could not start (the temporary-file volume was full), so no `./tla check`, `--checkpoint 1`, `facts`, `gen` or lint ran after these edits. No action, property, constant value, cfg directive or `@` header changed: edits are prose, `.tla` comments (the `Slots`/`Fleet` and `Lockers`/`Laptops` comments changed identically in each starter, reference and all twelve hand mutants, so GAP-external text still matches) and one cfg comment (`MCParcelLocker.anyopener.cfg`). Checked by reading instead: `Take` alone lacks the door guard; `ShutOnlyEmpty` rules out `WalkedAway`, not an open door left open; `ClassifyNoSubscript.cfg` expects `parse-error`; M1 to M3 (both domains) each leave a moved count in `UNCHANGED`; the reference `OneAtATime` accepts Rent and Repair fused into one step (each count moves by at most one)
- [x] framing: the `OneAtATime` requirement now says what a count model can express ("judged by the counts, no step may look like two bikes moving"), and the reference comments say the counts change as if one bike moved and that a fused two-move step with the same net effect is invisible; classify 7 no longer says a partial pass is "not evidence at all"; classify 6 says the module is rejected at level checking; classify 5's clock and the probe-1 "a spec never says a step must happen" are scoped; the review answer's turned-down `Shut` fix names the state it really rules out; the unrun "`ThroughTheDoor` then holds" claim is cut from the answer and the cfg comment; "half the skill", the README hook that answered handbook question 3, the handbook item 3 repeat and the two-tills test sentence are gone; the handbook verdict cites `Withdraw`'s comment
- [x] originality: all edits written for this course
- [x] accessibility: no structural change
- [x] privacy: no absolute paths, personal names or emails added
- [ ] numbers: no count added or removed. Unticked until `./tla facts --only checkpoints/CP1`, `./tla gen`, `prose-lint`, `ai-fixture-lint`, `pii-scan` and the length budgets are re-run
Notes: deferred until TLC can run, because a check never run is not evidence: `OneAtATime` is graded too weakly in both domains. `[][Next]_vars` and a docked-only bound both meet all four cfgs, since both shortcuts move `docked` (`stored`) by two. Needed: a two-bike `ReportBroken` shortcut that leaves `docked` alone (expect a violation of `OneAtATime`), and a legal single-bike move outside `Next` (expect pass), so that `[][Next]_vars` fails. Both READMEs now say that catching both shortcuts does not make a property right. Also deferred: a deadlock cfg for classify item 2 (the answers' intro now lists only the items that have a cfg). Declined: restructuring the twin so the reference cannot be renamed across (the README defines the twin as the same task in another domain, and a redesign needs TLC runs); the solution `ParcelLocker.cfg` header (it is not a fixture and needs no banner or `@goal`; `REVIEW.md` now says to compare the `PROPERTY` lines); "chapter 09 introduces" in probe 1's answer left as it was (not re-checked offline). Retagged M2 and M3 (both domains) from 03-03 to 02-02, to match M1; `Hidden.tla`'s `@lesson 03-05` for the count check is unchanged.

### Chapter 11 · Refinement is implication, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [ ] semantics: not re-run this round. The shell could not start (the volume holding the temporary directory was full), so no `./tla check`, `--gate 11`, `facts`, `gen` or lint ran after these edits. One spec changed, semantics-preserving: in 11-04-ex1 (`LockstepKV.tla`, starter and solution alike) the gap now holds only `ClockRule`, and `LockstepNext == Next /\ ClockRule` sits outside it, so a fill can no longer drop a protocol action; the formula is the same as before. No cfg, property, constant or `@` header changed. Checked by reading instead: `LockServer`'s `Release` sets `pc[c]` to "idle" in the step that sends the release; twin mutant M4 leaves `present` unchanged; gate mutants M2/M4 (and twin M2/M4) break `DirtyLineIsValid` (`CommittedJournalExists`), the others `CleanMatchesMemory` (`CleanJournalMatchesFile`); a `Failover` that only empties the backup is the action `BackupCrash`; only `SendData` appends to the data channel. Claims that a looser answer passes (README disclosures in 01-ex1, 01-ex2, 03-ex3, 05-ex1) are either derived (a weaker intent is implied whenever a stronger one is; a goal-assuming conjunct implies the goal) or rest on two auditors' TLC runs
- [x] framing: the 11-02 and 11-04 "never forgets" now says a written key never goes back to `NoVal`, and 11-02 names the overwrite-to-an-older-value gap; the write-once intent no longer "forbids a store"; 11-03's did-not-show no longer says safety shows nothing is lost; stuttering invariance credits `\EE`'s definition, not syntax alone (11-04, CONCEPTS); hiding is no longer the reason internal variables need no mapping (11-05, CONCEPTS); "distinct count is a fair proxy for the work" replaced; the 01-ex1 course tests bracket the claim instead of showing it "states the question" (README, EXPLAIN, lesson question aligned with g1); the 11-02 model answers name the real server/client gap; the 05-ex1 sender reason is the real mechanism; REVIEW-ANSWER no longer calls client retries an equivalent rule; "often", "rarely", "well understood", "simply", "Question -" and the "five more messages" and "no implementation worth having" lines are gone; the 11-05 commit z is scoped to runs with no read; the "refinement is renaming" distractor in 11-05 a is replaced by one about `got`; *Specifying Systems* chapter 5 is described as a theorem, not a check
- [x] originality: all edits written for this course; the §13.4 overlap of gate 11 with *Specifying Systems* chapter 5 is an open question for the owner (DECISIONS)
- [x] accessibility: no structural change; every commit keeps feedback for each choice
- [x] privacy: no absolute paths, personal names or emails added
- [ ] numbers: no `{{fact}}` added or removed. Unticked until `./tla facts --only 11`, `./tla gen` (commits 11-01 a band and b prompt, 11-03 a feedback y, 11-05 a choices z/w and feedback x/w/z changed, so `PREDICT.md` and `PREDICT-ANSWERS.md` need regenerating), `prose-lint`, `ai-fixture-lint`, `pii-scan` and the length budgets are re-run; the chapter README was trimmed to about 420 prose words by hand count
Notes: deferred until TLC can run, each disclosed in its README meanwhile where the folder is not a fixture: a strict-side check for 11-03-ex3 (a `Head(q)` action property on `Queue`, or a mutant board that claims out of posting order); a `Fairness` shape check or mutant protocol for 11-05-ex1; a `StartsFree` initial-state property for 11-02-ex2; action properties for 01-ex2's `Copy` and `BackupCrash`; an early-ack model whose refuting backup is non-empty (01-ex1); `[][Failover => primary' = backup]_vars` for the review (REVIEW.md now says a non-promoting `Failover` passes); two keys on shard A in `MCShardedKV.cfg` and a non-CHOOSE duplicating order in `MCReceiptPrinter`; a 03-ex2 shape that differs from `MCLoggedRelay`'s `ChanGot`; a twist for 05-ex2. Declined: rewriting the ten `WHAT.md` lines in a questioning voice (AUTHORING §7.8's own example states the mechanism); the arXiv link (§12.6 binds fixtures; §7.6 allows cited papers); a new twin domain (a redesign needs TLC runs; the owner may rule). Out of scope (engine): gate step 7 prints `property ?` on a refinement failure; the prose lint does not read commit blocks (DECISIONS open questions).

### Chapter 08 · Messages in a world that loses them, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [ ] semantics: not re-run this round. The shell could not start (the volume holding the temporary directory was full), so no `./tla check`, `--gate 08`, `facts`, `gen` or lint ran after these edits. No action, property, constant, cfg directive or `@` header changed. `.tla` and `.cfg` edits are comments only: the module headers of 01-ex2 `ConfigPush`, 02-ex1 `DepositLink`, 03-ex2 `ConfigPushQueue` and 05-ex1 `PaymentRetry` changed identically in starter and solution (outside the gaps, so GAP-external text still matches); `FairLink`, `TaskBoard`, `MCScoreFeed`, `MCScoreFeed.middle.cfg`, the solution `OrderTracking.tla`/`.cfg` and `fixed/MailPrefs.tla`. Checked by reading instead: the saved 08-04-ex1 output (`generated/out/.../AlternatingBit.txt`) never sends message 2, and its 5-step trace is the only one that short; `FairSpec` makes both `Send` and `Deliver` weakly fair; with `Lose`, the fixed `ConfigPush` reaches `sent = 2, msgs = {}, current = 1` (push, push, apply 1, lose 2); the solution `OrderTracking` with the constraint keeps 7 of 15 states, 5 of the 8 removed holding two or more events
- [x] framing: loss is free only for properties about the endpoints (08-02 math block, did-not-show, card 08-02-b, CONCEPTS), and a requirement guarded by "nothing in flight" such as `FinalIsLatest` needs an explicit `Lose`; 08-01's did-not-show no longer argues loss away by reachability; "fairness on some delivery" is qualified to sets that keep or keep receiving messages (08-02, CONCEPTS, `FairLink`); `FairLink.live` is credited to fairness on sending and delivering; the 08-04 fold and the 04-ex1 EXPLAIN now follow the trace TLC prints; the alternating-bit history is limited to the 1969 paper's half-duplex link, the TCP paragraph no longer says "ancestor" or blames windowing for 32-bit numbers; the ferry analogy is replaced by a serial-cable sensor; `MCScoreFeed` comments and the 08-mx README describe a state, not an arrival order; solution headers no longer describe the starter's bug; the review cfg comment no longer says "exactly"; `Overtaken` and the ai2 mutant description match their definitions; HINTS' 08-01 model answer counts the N = 3 grader; REVIEW.md says the run has three cfgs; "famous", "most people", "usually", "most real messages", "yes, always", "that is the whole point", "the same shape is everywhere", the rhetorical question, a repeated "It passes." and the "claim" pun are gone; 04-ex2 step 1 says what the trace shows; 01-ex1 says to delete the GAP marker; 03-ex2 points at the raw log for an unexpected exception; 03-ex3 says coverage kills Next-disjunct survivors; 02-ex2, 04-ex1 and 04-ex2 say which variables each side may read
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; every commit keeps feedback for each choice
- [x] privacy: no absolute paths, personal names or emails added
- [ ] numbers: no `{{fact}}` added or removed. Unticked until `./tla facts --only 08`, `./tla gen` (choices of 01 a, 02 a, 03 a, 04 a, 05 a and 05 b reordered, so the seven right answers sit at x three times, y once and z three times instead of y seven times; 02 b feedback z and card 08-02-b changed; so `PREDICT.md`, `PREDICT-ANSWERS.md` and `drills/CARDS.md` need regenerating), `prose-lint`, `ai-fixture-lint`, `pii-scan` and the length budgets are re-run; the chapter README is about 495 words by hand count, and lesson 02's REASON grew by about 50 words
Notes: deferred until TLC can run, because a check never run is not evidence: a stale-arrival witness in `MCOrderTracking` (a lowest-rank-first storefront passes all three cfgs) plus a fourth wrong fix in REVIEW-ANSWER and `MCWrongFixes`; an action-property `NeverMiddleFirst` for 08-mx (a two-CHOOSE phone passes); `OlderApplied` and `AppliesNewer` in the 01-ex2 grader (a final-version-only or `sent`-reading replica passes); a middle-position check for 08-ai1 (a LIFO link passes); a conservation invariant and a skip-the-front witness for `MCEventFeed.reorder.cfg`; a non-front-loss witness and a `Len(chan) <= Cap` check for 08-03-ex3; `OnlySent` in `DepositLink.cfg`; hidden invariants `DisplayedMeansAcked` / `CountedMeansConfirmed` for gate 08 and its twin (a Deliver/Store that never acknowledges passes the gate). The 08-02 sentence about the lossy fixed replica is a hand derivation until a committed model backs it. Declined: the CONCEPTS warm-up quote (the generated output prints exactly "expected outcome met: coverage-gap Apply"); the CONCEPTS line "with weak fairness on delivering each message, yes" (it is about a message already in the set); renaming the cfg gap in 03-ex3 (the README names "gap g1 in `LossyFifo.cfg`"; a rename needs the engine's gap rules checked). Course-wide, recorded in DECISIONS: `WHAT.md` voice versus BUILDER-NOTES rule 8; the HINTS preamble; correct-choice position; the README "goal not met" boilerplate. Out of scope (engine): each TLC run leaves an empty `/tmp/tlc-*` directory and these exhausted the inodes on `/tmp` (the cause of this round's blocked shell); folder mode `./tla check solutions/chapters/08-messages` parses `Hidden.cfg` directly and fails on the `GateHidden` module name; a TLC exception's detail line appears only in the raw log; NOTES.md has no 08-review/08-ai1/08-ai2 headings.

### Chapter 12 · Taming the state space, choosing your evidence, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: `sh scripts/ci/specs-shard.sh 12` (check --all semantics: every cfg, solution overlay, `@goal`/`@expect` pairing, gate reference and hand mutant) printed "148 of 148 checks passed"; `./tla check 12-01` to `12-06` met every expected outcome (9, 10, 13, 4, 10, 6); `./tla check 12-gate` and `12-gate-twin` on the starters stop at step 2 (gaps open), as they should. New: `TwoPhaseCommit.abort.cfg` and `EventuallyCommits` in 12-01-ex1 (DECISIONS, "Chapter 12 integrity round, resumed"); a forcing and a vacuous `FairSpec` now fail it. Comment-only edits: `PetersonInductive` (`turn` means the process that may enter; each step atomic, including `Enter`'s two reads), `MCPetersonInductive` (the sim cfg's trace can be longer than one step), `RecantingCommit` (the bug's real precondition), `TokenRing`, `Election.cfg`, the gates' `WithinBudget` comments, the 01-ex1 grader, `MCTaskBoardDeps` solution header
- [x] framing: 12-04's rarity argument follows the spec (a voter may recant; more than half the moves rule the bug out at the start, not at every step); small-scope hypothesis credited to Daniel Jackson, "perhaps most" cut; "inductive but false somewhere reachable" replaced by "passes the one-step check but fails `Init => Inv`" in 12-05, CONCEPTS, HINTS and the 05-ex1 EXPLAIN; view soundness now says the counter's only mention is a `TypeOK` conjunct true in every state (12-02, 02-ex1 solution, HINTS for 12-02 and both gates); gate READMEs say a cap fits the budget and is caught by the witnesses or coverage; shortest counterexample limited to invariants; intermediate liveness checks mentioned; "the happy path", "a little more than three", "one canonical copy", "industrial", the assistant generalisation, "often" and the M17/M18 codes cut
- [x] originality: all edits written for this course; the 12-05 CONCEPTS worked example is now a counter with a pending flag, not the 06-ex1 answer, and the 12-02 recap no longer names 02-ex2's wrong move
- [x] accessibility: no structural change; every commit keeps feedback for each choice; PREDICT prompts for 12-01 a, 12-03 b, 12-05 b and 12-06 b now stand alone
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: `./tla facts --only 12` then `facts --check --only 12` ("facts are fresh"), `./tla gen` and `gen --check` fresh; `prose-lint` reports nothing under chapter 12; `ai-fixture-lint` 0 errors; `headers-check` 0 errors; chapter README 486 words
Notes: declined: the environment blocker (disk and inodes are fine now; the shard run above replaces the learner walk it asked for); extending the abort pattern to 01-ex2 and 03-ex2 (see DECISIONS). Open, owner to rule (DECISIONS, chapter 12 integrity round): the §11.10 "optional-tools workflow" sentence, the §11.8 evidence table's wording, the TLAPS link's new host.

### Checkpoint CP4 · after chapter 14, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: on a scratch root holding only CP4, `./tla --root <scratch> check --all` printed "60 of 60 checks passed", both references passing every gate step and killing 7/7 hand mutants (new: `VersionFill`, `VersionFill.plain`, `WaitFills`, `SplitFetch` in the review solution, `spec/crashes/UnboundedCrashes`); `./tla check` on `checkpoints/CP4-after-14/review`, both trace folders and the solution tree met every expected outcome (the folder run's two `Hidden.cfg` parse errors are the known `GateHidden` module-name case); the solution `PriceCache.tla` copied over the learner's makes both review cfgs print "goal met: pass"; `./tla check --checkpoint 4` and `--twin` on the skeletons exit 1 at the hidden step. New witness `ShortViolation` makes `MCQuorumStore.shortest` non-vacuous. Mutants: a header line says their comments are the reference's
- [x] framing: review step 5 lets a fix add a variable (it changes no existing conjunct of `TypeOK`/`Init`), and the "do not count" bullet matches, so the reference fix counts by its own rule; step 2 asks for the shortest behavior that breaks `Fresh` (a five-step fill before the second delete is transient, and the answer says why); the answer derives the six steps and cites the generated count of `AgentPriceCache` for what `-depth` counts; the version fix needs a tombstone (`VersionFill` passes, `VersionFill.plain` fails); the Redis token compares a per-miss value; `CompareFill.cfg` is cited; a job that waits for readers joins the "do not count" list; the split miss-then-read is checked; FAIRNESS: Resend can be disabled by Hear, Receive's "never continuously" is about the defeating behavior, a partition stops confirmations from then on, and the crash-budget sentence now names the behavior that defeats every fairness on these steps, backed by `UnboundedCrashes.cfg` (strong fairness on all five machines, `Liveness` violated); classify item 1 names an operator on the PROPERTY line, item 2 says "for example" and "the usual honest shape", item 7 says per thread, item 8 says `now = 5`; garage question 4 counts the log, not the contract; quorum item 4 says item 2's replicas change; CP4 README uses CP3's AI sentence, drops the hand-typed time total and the "most" chapter list, says the progress mark is for the spec only, and lists the trace criterion and the probes' status; probe answers say nothing records them (DECISIONS, CP2 open question 4); probe 1's stem is cut to the protocol and no longer rules out x; probe 2's options are balanced; twin mapping reads the system's variables, not the server's
- [x] originality: all edits written for this course
- [x] accessibility: no structural change
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [ ] numbers: `./tla facts --only checkpoints/CP4` then `facts --check --only checkpoints/CP4` ("facts are fresh", 48 cfgs); `prose-lint` and `ai-fixture-lint` report nothing under CP4; spec requirement 294 words, twin 300 (`wc -w`). Unticked: `./tla gen` stops on a chapter 16 setup problem outside this scope
Notes: declined: restructuring the twin (AUTHORING §5.2 asks for an isomorphic twin, and both READMEs already say it is the same task in other words); the scaffolding in the requirement's list of machines (recorded in DECISIONS, "Checkpoint CP4 builder: review round 1", item 1); the auditors' claim that strong fairness on `Flush` survives unbounded crashes (`UnboundedCrashes.cfg` refutes it: a crash after every restart, with losses while down, keeps `Receive` from ever being enabled), and the matching strong-fairness alternative in classify item 2. Cross-unit: CP1's README and probe answers still say the progress page shows delayed-transfer accuracy.

### Chapter 06 · Concurrency is interleaving, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: 54 findings from four audits, each re-checked; 51 fixed, 3 declined. Graders tightened, each tried on a scratch root with the wrong answer the audit named: 02-ex1 `MCTaskBoard.cfg` gains witnesses `FirstPickT1`/`FirstPickT2` (a `CHOOSE` pick: "FirstPickT2 NOT reached", 1 of 2 met); 02-ex2 `BackOffOnlyWhenTaken` now says where a failed claim goes (BackOff to `"done"`, or keeping `mine`: "got property BackOffOnlyWhenTaken"); 01-ex2 `MCSeatReserve.cfg` runs three clients and two seats (`sold = 0` and `sold < 1`: 1 of 2 met); 04-ex1 `MCNaiveMutex` is now a safe mutex that raises its flag before it looks and may step back (flag-based and `~flag` claims: "got violation MutualExclusion"); 02-ex3 gains `MCJobQueueReqs.cfg` (the learner's `Spec` with `NoJobTwice`, `NoJobLost` and `LetsGo`, witnesses `AllRun BothBusy`): an early `Quit` with no invariant lines in the learner's cfg, and a `Run` that keeps its job, each get "goal not met" there; `BothBusy` is now about `pc`; `LockedTransfer` (lesson, masked and 05-ex2 cfgs, starter and solution) checks `LocksHeld`; `AloneInside` in `specs/PetersonByHand.tla` and 04-ex2 (starter and solution) adds `turn = Other(p)`, and the new `solutions/…/specs/MCTurnMutexAlone.cfg` checks the prose against attempt 3: no violation of `NotAloneOffTurn` in 24 distinct states, witness `InsideOtherGone` reached. The second wrong review fix (Fail retries holding the slot) passes both graders, as confirmed on the scratch root; REVIEW-ANSWER names it next to the janitor. Runs: `./tla check chapters/06-concurrency-is-interleaving` 44 of 44; the solutions folder 38 of 40 (the two misses are the `Hidden.cfg` engine issue); `./tla check 06-01` to `06-05`, `06-review`, `06-ai1`, `06-mx` all met; `--gate 06` and `--twin` skeletons "gate not passed", and with the references laid over, "gate passed" (6/6 hand mutants, 5/5 killable systematic); `./tla facts --only 06` then `facts --check --only 06` fresh
- [x] framing: preemptive versus cooperative scheduling (02 commit a), one core versus many and network round trips (01 folds, 03 commit b), test-and-set no longer named for a two-word step, isolation not atomicity (card 06-03-b), lock ordering argued by a chain of waits, `Unlock` releases both locks in one step, "Databases detect it" names PostgreSQL and InnoDB, "strict turn" sentence matches `TurnMutex`'s `Init`, "at most one shared variable", attempt 2 "can jam with nobody inside", the safety-only cfgs named as the one exception to 06-05's rule, the trace-hides-unchanged-values note in 03's LAB, REVIEW step 2 says how to turn deadlock checking on, gate READMEs no longer list "deadlock checking stays on" as a step-2 check, the glue described as "no other client may recheck or book in between", ANSWER.md's shape claim scoped to one seat, EXPLAIN 02-ex3 and 04-ex1 corrected; strawman distractors in 03 a and 04 b replaced; repeated recipes, the RECALL filler, throat-clearing and the README boilerplate cut; hint 3 of 02-ex3, 04-ex2 and 05-ex2 stop short of the formula; twin README puts the bin on a shelf, to match `ShelfEmptied`
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; every commit keeps feedback for each choice
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: no hand-typed counts added; `prose-lint` and `node site/build.mjs` report nothing under chapter 06 (the gate and REVIEW "step N" references were reworded); `ai-fixture-lint` 0 errors; `gap-check` clean for chapter 06; `./tla gen` regenerated 06 `PREDICT.md`/`PREDICT-ANSWERS.md` (a later `gen` stops on a chapter 16 setup problem outside this scope)
Notes: declined: the solution `PetersonByHand.tla` header rewrite (`gap-check` requires it to match the starter outside GAPs; DECISIONS open question 2); the README web URL (generated on every chapter, allow-listed host, live at launch per AUTHORING §1 and decision 72); folder-mode `Hidden.cfg` failures (engine). Partly declined: renaming the exercise's `MCSeatReserve` (HINTS now says "the exercise's `MCSeatReserve.cfg`"); restructuring 04-ex2 and 05-ex2 (the lessons teach Peterson's order and lock ordering by design; 04-ex2 already asks for a trace reading and a sentence, "That is your Core exercise" is gone, and hint 3s no longer give the answer); tightening `AfterFailure` with a history variable (REVIEW-ANSWER lists the fix instead). Cross-unit: engine requests in DECISIONS (gate step 2 and `CHECK_DEADLOCK FALSE`, folder mode and `Hidden.cfg`, the initial-state deadlock wording); a 07 `CoffeePass.tla` gap-check error and a chapter 16 `./tla gen` setup problem seen while running the course-wide tools.


### Capstone job-queue-with-leases, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check capstones/job-queue-with-leases/spec` "13 of 13 checks met their expected outcome"; `./tla check solutions/capstones/job-queue-with-leases/spec` 18 of 19, the miss being folder mode parsing `Hidden.tla` (module `GateHidden`), as chapter 08 reports; `./tla --root <copy of this capstone> check --all` "48 of 48 checks passed" (every cfg, overlay rule and `@goal`/`@expect` pairing); the grading run of README "Grade the spec" fails the starter at step 2 with no mutant text, and with the reference files laid over it prints "gate passed" (476 distinct states, three hidden witnesses, 8/8 hand and 3/3 killable systematic mutants, `Ref!Spec`); against the reference TraceSpec `./tla validate --log` accepts A 23, A 33, B 11 and agent 13 and rejects B 7 at entry 10 and agent 26 at entry 6; `./tla validate jobqueue_a --seed 5` and the agent's path with `--seed 13` print "trace accepted"; the bare name `jobqueue_agent` prints "no implementation". New: calibrations `ackrefused` and `nackrefused` (DECISIONS, this round, item 1). Scratch probes behind prose: per-conjunct kill matrix for M1 to M8 (DECISIONS item 4); `Liveness` fails without receive fairness (both workers idle, `j1` queued) and passes with per-pair or global receive fairness; the two wrong mappings in the reference `PROPERTIES.md` break `Ref!Spec` at the first receive and the first ack; loosening `Holds` leaves agent 26 rejected at entry 6 and lets the receipt calibration through
- [x] framing: `runs` is successful runs (BRIEF, `JobQueue.tla`, `GateRef.tla`, reference DECISIONS and PROPERTIES); "never exactly once"; fairness rule addressed to the learner's fairness; machine closure (*Specifying Systems* 8.9.2) replaces "nothing checks that fairness can be met" for WF/SF of actions of `Next`, in BRIEF and the reference DECISIONS; per-pair receive fairness is weaker than per worker, not stronger; a lost ack looks like a crash after the run and `runs` undercounts it, a repeated ack is refused because the job is no longer leased; `"dead"` is final in `GateRef`, not in the requirements; clause 5 needs fresh numbers, a putting-down acker and final done, and `AckRule` is blind to M6; `Liveness` also kills M1, M4 and M6; the agent's code breaks the given contract (acceptance item 2) rather than slipping through it; TraceSpec header no longer claims every wrong guard shows; BRIEF's hidden-check list adds the delivery bound and one latest holder; README opening, "stop most people", "the owner would sign that", "likeliest" and the repeated grader caveat cut; rubric column 1 for `abstraction` and `hostile-env` now needs work the template does not supply; HINTS' `AckRule` list adds `receives'`; contract ack guard names the holder and points at `JobQueueProps.tla`
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; the evidence table and lesson 16-03 are now links
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [ ] numbers: `./tla facts --only capstones/job-queue-with-leases` (31 cfgs) and `facts --check` "facts are fresh"; `prose-lint` reports nothing under this capstone; `ai-fixture-lint` 0 errors; `spdx-check` 0 errors (the new calibration logs share the existing NOTICE warning). Unticked: `./tla gen` stops on another unit's file (`chapters/16-…/lessons/04-untrusted-output-as-adversary.md`: "band low of commit b needs `| misc=<tag>`"); this capstone has no generated page inputs, so gen should be rerun once that is fixed
Notes: declined: both environment blockers (the shell works; every run above replaces them); committing a B log that shows the bug (committed `jobqueue_b-seed7.ndjson` is rejected at entry 10, an expiry re-queuing `j2` after its third delivery). Open, owner to rule (DECISIONS, this round): capstone time estimates and README length against §3.1 and rule 14; the kill matrix without committed cfgs. The reference `PROPERTIES.md` replaces the template's "What TLC printed" column with a recipe to repeat each cell.

### Capstone agent-orchestrator, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: 54 findings from four audits (several duplicated across lenses), each re-checked; 51 fixed, 3 declined. `./tla check capstones/agent-orchestrator/spec` "7 of 7 checks met their expected outcome" (starter states); `./tla check solutions/capstones/agent-orchestrator/spec` 25 of 26, the miss being folder mode parsing `Hidden.tla` (module `GateHidden`), as before; new `MCMutants.M11.cfg` (property `CancelReason`) and `MCMutants.M11-rest.cfg` (pass, every action, three witnesses); `MCMutants.M4-rest.cfg` now also checks `CancelReason` and `Liveness` (pass). Scratch gate root, reference laid over the starter: all seven steps pass, 10/10 hand mutants, 3/3 killable systematic mutants. Scratch stages with `Cancel`'s reason clause or `Dispatch`'s free-worker guard removed meet every starter goal (README now says so). Stage recipe outside the repository prints "goal met: pass"; `./tla validate --log` finds the TraceSpec for both agent logs.
- [x] framing: witness `RetryInFlightAfterRun` requires the key to have run; fairness comment names Execute's as an assumption about the tool; deadlock comment corrected; "two tasks compete for the budget", not for workers; grader described in the future tense; contract acceptance draws seeds at CI time and excludes the `--no-dedupe` log; cancelled-task rule moved from assumptions to the interface; memo no longer claims a lost reply in `orch_b-seed4`, quotes the M5 counterexample and the nodedupe verdict.
- [x] originality: all edits written for this course
- [x] accessibility: no structural change
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [ ] numbers: `./tla facts --only capstones/agent-orchestrator` (32 cfgs); new counts via `{{fact}}` (symmetry distinct counts, M5 trace length); `prose-lint`, `ai-fixture-lint`, `gap-check` report nothing under this capstone. Unticked: `./tla gen` stops on a setup problem in `chapters/16-specifying-agentic-systems/lessons/04-untrusted-output-as-adversary.md`, outside this scope.
Notes: declined: the environment blocker (the shell works; runs above); learner-side fairness mutants (would publish GAP g12's answer); a curated wrong-`spent` fixture (no shipped verdict is wrong; the pin is correct); RUBRIC's not-yet-available notice (it states the interim mastery bar, BRIEF already points to README). See DECISIONS, "Capstone agent-orchestrator integrity round".

### Checkpoint CP2 · after chapter 08, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check checkpoints/CP2-after-08` "8 of 8 checks met their expected outcome"; `./tla check solutions/checkpoints/CP2-after-08` 24 of 26, the misses being folder mode parsing the two `Hidden.tla` files (module `GateHidden`, DECISIONS CP2 open question 2); `./tla check --checkpoint 2` and `--twin` on the skeletons exit 1; on a scratch copy with the references laid over the skeletons both print "gate passed" (62 distinct states, four hidden witnesses, 7/7 hand and 2/2 killable systematic mutants). Hidden checks strengthened in both `Hidden.tla`/`Hidden.cfg`: `StuckOnlyWhenDone` now uses `ENABLED <<Next>>_vars`, and a new `NetNeverShrinks` (08-01) holds the learner to "messages are never removed". Before the change, on scratch learner specs, a stuttering-ignore `Pick` plus a `Ship` that hears only one picker, and a `Pick` that removes an ignored request, each printed "gate passed" on both specs; after it they fail `StuckOnlyWhenDone` and `NetNeverShrinks`, while a stuttering-ignore `Pick`, with or without a `Finished` disjunct, still passes. New learner cfgs `spec/PickPackProps.cfg` and `spec/twin/LabSamplesProps.cfg` (three orders or samples, `Safety` on the learner's own spec, as CP1's `BikeDockProps.cfg`), with solution twins passing in 468 distinct states. The solution `RideDispatch.fixed.cfg` now has `@coverage: all` ("all 4 actions fired", `Missed` included). The review's three non-fixes named in REVIEW-ANSWER (exclusive offers in `See`; `Accept` guarded on the other apps' state) and the guard-only fix each pass both learner cfgs (scratch). With `TypeOK` on and `MaxLoad` a model value, TLC stops in `0..MaxLoad` on the initial state (scratch), which classify item 5 now says
- [x] framing: twin requirement "before its test is finished" matches the primary and the reference `Safety`; Props headers, README item 2 ("the supplied cfg") and item 6 agree on where `Safety` is checked; README item 3 names the network; witness comments match their predicates; "reads the warehouse's variables" narrowed to the same fact; the lock "keeps other lock-takers out"; the pull request's checklist, not the whole pull request, is true; the `MCRideDispatch` check is described as the weaker claim it is; classify item 4 cut to three verdicts with one mechanism each and "may still be answered later"; preamble limited to the items with cfgs; probe 1 re-poses 05-02 a and b; `SplitLoad` comment true for `MaxLoad = 1`; cut "half the skill", "the way a real dispatch server does it", "a common shape", the croissant filler line and the repeated grading list; trace tasks say the printed trace names the action, not its argument or process; REVIEW step 5 unambiguous and self-policed; model review comment cut to two asks; loyalty question 3 asks for one property; pass bar "at least eight"
- [x] originality: all edits written for this course
- [x] accessibility: plain markdown; the README's lost blank line before "Before you start" restored
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: `./tla facts --only checkpoints/CP2` (32 cfgs) and `facts --check --only checkpoints/CP2` "facts are fresh"; `./tla gen` ran ("37 files up to date"); `prose-lint`, `ai-fixture-lint`, `pii-scan`, `gap-check`, `pluscal-check` and `name-denylist-scan` report nothing under CP2
Notes: declined: the environment blocker (the shell works; every run above replaces it); "why big enough" comments on the review's `RideDispatch.tla` constants (the reviewed module's size is the flaw under review, so such a comment would be false or give the answer away); a cfg for classify item 6's hand-written deadlock and item 8's resend (the preamble now calls those statements arguments). `RoomModes` gained `vars`; `RoomModes`, `CarParkGates` and `ClassifyRecords` constants now say why their sizes suffice. Cross-unit: `./tla` prints TLC message 2154 raw ("@!@!@STARTMSG 2154:0 @!@!@") instead of its text (engine); for `PickPackProps.cfg` the starter "next: fill" line lists only `PickPack.tla`'s GAPs, not `PickPackProps.tla`'s (engine); no rendered page carries a commit widget keyed `CP…`, so the progress page's "Transfer probes" count (AUTHORING §5.3) can never fill (site).

### Checkpoint CP3 (after chapter 12), integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: 41 findings from four audits, each re-checked; 39 fixed, 2 declined. Part of the prose was already in the working tree from an interrupted run of this unit, and was re-verified here. Every cfg folder in scope run with `./tla check`: starter review 2/2, traces 2/2 and 1/1, spec skeletons 2/2 each; solutions classify 14/14, review 9/9, traces 2/2 and 3/3, transfer 6/6, spec 2/3 and twin 2/3 (the miss is folder mode parsing `Hidden.tla`, module `GateHidden`, as before). A scratch root holding only CP3 passes `./tla --root <copy> check --all` (59 of 59: overlay rule and both gate references). `./tla check --checkpoint 3` and `--twin` on the skeletons exit 1 with no mutant named; both references pass all seven steps (6/6 hand, 3/3 killable systematic mutants). On a scratch learner root: an `Answer` that reads `service` fails step 5 naming 08-05, with or without a `Hear` that keeps the ack (the old witness let the pair pass); a two-conjunct `Safety` and extra `WF_vars(Fire)` pass, as the solution and README now say; on the review starter, guards that read `inside` meet both goals, which `REVIEW.md` now forbids. New cfgs: `MCGallery.drift`, `MCGallery.lockdrift`, `ClassifyLine.often.live`, `ClassifyLine.forgood.live`, `ClassifyUpload.live`, `ClassifyUpload.fair.live`; `ExportA`/`ExportB` replace `ShortExport`/`CleanExport`
- [x] framing: the spec READMEs state fair loss as an assumption ("Assume it does promise this much"), not as what engineers have learned; the review answer no longer calls the teammate's witness true evidence of a full room, and says what the constraint and the lock leave racing
- [x] originality: all edits written for this course
- [x] accessibility: plain markdown, no structural change
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` and `name-denylist-scan` 0 errors
- [x] numbers: `./tla facts --only checkpoints/CP3` (47 cfgs) and `facts --check --only checkpoints/CP3` "facts are fresh"; `./tla gen` "37 files up to date"; `prose-lint`, `ai-fixture-lint`, `gap-check`, `spdx-check` and `headers-check` report nothing under CP3; the hand-typed lasso length in classify item 4 is gone with the item's rewrite
Notes: declined: `AGENTS.md`'s untrusted list (outside this scope; DECISIONS, "Checkpoint CP3 integrity round", open question 1) and the environment blocker (the shell works; every run above replaces it). Decisions: DECISIONS, "Checkpoint CP3 integrity round", items 1 to 4; item 2 reverses CP3 item 25.

### Capstone your-system · Finish the thread · integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: 46 findings from four audits, each re-checked; 43 fixed, 2 environment blockers resolved by running everything in this session (the disk had space again), 1 declined (the truncated lasso label is engine output). New cfgs: `hand-mutants/M4-ignore-duplicates/MCRelay.live.cfg` (`property PromiseLiveness`, with byte-identical `MCRelay.tla` and `RelayPromise.tla`), so the refinement's liveness half now has a killing mutant; `solutions/…/RelayRestart.live.cfg` (`pass`, witness and full coverage) under the new `RestartFairSpec`, so liveness with durable restarts is checked, not only argued. `./tla check capstones/your-system/example` 11 of 11, M1 2/2, M2 1/1, M3 1/1, M4 3/3, `./tla check solutions/capstones/your-system/example` 7 of 7. `./tla validate --log` on both agent logs: seed1 "trace accepted", seed2 "first divergence at entry 7 of 8". The `cmp` loop prints one line per mutant, each naming `Relay.tla`. A scratch probe (not committed) with SF on `Apply` and `Reack` and WF on `Confirm` still fails `EveryEventConfirmed`, which backs the rewritten `RelayWeakFair` row
- [x] framing: the README hook no longer tells the canned handoff as a real event or gives away either log's verdict; the practice predicts from the raw logs before `MESSAGE.md`; the `relay-handoff` tags are named as tags of the scenario, absent from the course repository; the memo's heading, claim scoping, "every run without a restart" and likeliest-failure order are corrected; the shop's outbox (`Events` is a constant) is a listed abstraction and the tightened contract requires it durable; crash loops replace "liveness under restarts" as the stated gap; the ack is outside the transaction in the handed contract and in every `Relay.tla` copy
- [x] originality: all edits written for this course
- [x] accessibility: plain markdown, no structural change
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: `./tla facts --only capstones/your-system` (25 cfgs) and `--only solutions/capstones/your-system` (7 cfgs), `facts --check` on both "facts are fresh"; `./tla gen` and `gen --check` fresh (37 files); `prose-lint` and `ai-fixture-lint` report nothing in scope (one "step 3" hit fixed); `spdx-check` warns on the same `.ndjson`/`provenance.json` files as before
Notes: capstone README 497 words; `example/README.md` 756, over the chapter-README budget, kept as the example's file map after merging its two stop notices. Cross-unit: lesson 12-03 gives the cycle-correspondence reason for symmetry and liveness, which this unit replaced with the permuted-states one; the engine truncates a loop-back label whose argument is a record (`Lose([type  back to state 15` in `RelayWeakFair.txt`). Decisions: DECISIONS, "Capstone your-system integrity round".

### drills · Idiom reps and mastery drills D1, D2 (and twins), integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in scope run with `./tla check` on the pinned jar: the 12 rep folders and 4 drill folders meet every starter `@expect` (28 cfgs, exit 0); every solution cfg meets its outcome with full coverage and its witnesses, except the four `Hidden.cfg` files, which only the gate runner parses (drills open question 4); `scripts/ci/specs-shard.sh drills` (`check --all` on a scratch root): 109 of 109. Graded as gates on a scratch root (drills as chapters 91 and 92): skeleton exits 1 with no mutant text; D1 and twin pass all steps (50 distinct states, 9/9 hand, 10/10 systematic); D2 and twin pass all steps (160 distinct states, 8/8 hand, 2/2 systematic, `Ref!Spec`). Wrong answers run on scratch copies: rep-01 `watered' = watered \cup {zone}` and `watered' = 1..Zones` (property `RecordedOnlyWhenOpened`), `UNCHANGED vars` (TLC warning, `MoveOn` never fired); rep-03 `0..Slots + 1`, `0..2 * Slots`, `Nat` (first cfg passes), `0..Slots - 1`, `riding \in 0..Slots` (grader violated); rep-04 "not every train on the track" (`SingleTrack.three.cfg` passes), "no two on the track", `pos[a] = "track" => pos[b] # "clear"`, "nobody on the track" (grader violated); rep-06 newest caller (violation in 4 states); rep-08 `ringing ~> ~ringing` (meets both goals, as the README now says), `<>(door = "open")` (fair cfg violated); rep-09 `SF_vars(Dock)` passes, `SF_vars(Next)` and `WF_vars(Next)` fail, `<>(robot = "docked")` and `WF_vars(robot' = "docked" /\ UNCHANGED beacon)` pass, `WF_vars(robot' = "docked")` is a TLC error; rep-11 `tens + ones`, swapped digits, `10 * tens` (property `Init`); rep-02 `hook'[h] = c` (TLC error); D2 constant mapping (live cfg: witness `RotaTurnTaken` not reached), weak fairness on `GiveUp` (ceiling passes), on `Want` (ceiling: property `Spec`), no fairness on `Collect` (live cfg fails) plus weak fairness on `GiveUp` (live cfg passes: the stall is hidden), `WF_vars(Next)` (live cfg fails)
- [x] framing: rep-12's Python now takes the steps the model takes; "stronger than at most one" is now "a claim the fixed line breaks"; D2's `GiveUp` parenthetical says what weak fairness on it does and does not rule out; the ceiling check is described as a check of your fairness against strong fairness on your own routine steps; invented mechanisms (a time limit, a ten-minute rule) removed from the references and mutants; D1's weak justification no longer called false; the drill READMEs say that a local pass cannot show the properties are right; "often" and "almost always" replaced
- [x] originality: all edits written for this course
- [x] accessibility: plain Markdown, no structural change
- [x] privacy: no absolute paths, personal names or emails added (changed files searched); `pii-scan` 0 errors
- [x] numbers: no counts added to prose except rep-03's three riders (a constant); trace lengths in rep `EXPLAIN.md` files checked against `generated/out/` and scratch runs (DECISIONS, "Drills integrity round", item 4); `./tla facts --only drills` (57 cfgs) and `facts --check --only drills` fresh; `./tla gen` 37 files up to date, `gen --check` fresh; `prose-lint` reports nothing in scope; `ai-fixture-lint`, `gap-check`, `headers-check`, `pluscal-check` 0 errors; `spdx-check` no warning in scope
Notes: DECISIONS, "Drills integrity round", items 1 to 5 and one open question. Rep READMEs are 177 to 316 words; the drill READMEs grew by about 30 words each.

### 09-01, 09-02, 09-03, 09-04, 09-05, 09-review, 09-ai1, 09-mx, 09-gate, 09-gate-twin · Chapter 09 integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: 62 findings from four audits, each re-checked; 56 fixed, 6 declined. Part of the lesson, spec, CONCEPTS and HINTS prose was already in the working tree from an interrupted run of this unit, and was re-verified here (the nearest-first lasso against its trace: the tie at the middle floor, the knot at state 7). On a scratch root holding only chapter 09 and its solutions, `./tla check --all` passes 228 of 228, including both gate references with 7 of 7 hand mutants. On the real tree `./tla check 09-01` to `09-05`, `09-review`, `09-ai1` and `09-mx` exit 0 (13, 15, 9, 7, 24, 4, 5 and 2 checks); `--gate 09` and `--twin` on the skeletons exit 1 and name no mutant. Solved exercises on a scratch root meet every goal (09-01-ex1 2/2, 09-01-ex2 7/7, 09-02-ex1 4/4, 09-04-ex1 2/2, 09-04-ex2 3/3, 09-05-ex1 4/4, 09-05-ex3 8/8). Wrong answers, each failing exactly one named cfg: a `Stop` that turns the other light green (`GreenOnlyFromAllRed`), `(asked = Max) ~> (answered = Max)` (batch desk), `[]<>On /\ []<>North` (blinking lamp), `printed >= Pages - 1` and `head = "idle"` (idle jam), an off-by-one `Hold` with a loose `TypeOK` (`HoldsWithinLimit`), a gate `Turn` or twin `TurnAround` without its guard, and a gate `Init` sweeping down (hidden step 3). Claims new to EXPLAIN were run once: the `~ENABLED` guard passes 09-05-ex1 4/4 and the fixed review 4/4
- [x] framing: every comment on `WF_vars(Next)` over an environment action now says it forces the person too, backed by `Elevator.callers.cfg` and `MCKettleUser.cfg`; the kettle EXPLAIN's "about the element, not the user" is gone; the stutter reading has three cases, and a loop can be an environment to assume away
- [x] originality: all edits written for this course
- [x] accessibility: plain markdown, no structural change
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors; `name-denylist-scan` has no list to scan
- [x] numbers: `./tla facts --only 09` (150 cfgs) and `facts --check --only 09` fresh; `./tla gen` and `gen --check` "37 files up to date"; `prose-lint`, `gap-check`, `headers-check` and `ai-fixture-lint` report nothing for chapter 09, `spdx-check` only the known `provenance.json` warning; `node site/build.mjs` (scratch `--out`) reports nothing for chapter 09 (09-03 REASON trimmed under 1,000 words)
Notes: decisions and declines in DECISIONS, "Chapter 09 integrity round", items 1 to 6. Declined: the engine's goal counting, trace labels and temporary folders (outside this scope; open question 1), the repeated README sentence, the `WHAT.md` voice, rendered facts in the repository copy. Declined in part: NOTES sections for the AI item and the review, grading `PROPERTY ToastPops` in the safety cfg, removing `NorthAgainAndAgain`.

### Chapter 10 · Fairness, derived, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check chapters/10-fairness` printed "73 of 73 checks met their expected outcome"; `./tla check solutions/chapters/10-fairness` met every expected outcome except the two `Hidden.cfg` parse errors of folder mode (DECISIONS, chapter 10 integrity round, open question 1b); `./tla check` exits 0 for 10-01 to 10-05, 10-mx, 10-review, 10-ai1, 10-ai2 and 10-ai3; `--gate 10` and `--gate 10 --twin` on the skeletons exit 1 with no mutant named; on a scratch learner root both references pass every gate step (10/10 hand mutants, 60 distinct states). Wrong answers now caught, each run once: a `B`-only and an `A`-only `NoStarvation` (10-01-ex1), `HandWF` without angle brackets and `[]<>(~ENABLED <<act>>_vars)` (10-02-ex2), a guard on `Right(p)` (10-04-ex1), fairness on the first `Claim` (10-05-ex1), a `Retry` that confirms (10-05-ex2). New cfgs: `MCFairLock.mirror.cfg`, `MCFairLock.next.cfg`, `MCFairLock.next.converse.cfg`, `TaskBoardPlusCal.ceiling.cfg`; new checks `OnlyDeliveryConfirms`, `RetrySends`, `CourseTypeOK`. `TaskBoardPlusCal` (specs, 05-ex1 starter and solution) uses `Claim:-` and the leads-to `EventuallyClaimed`, translations regenerated with the pinned `pcal.trans`
- [x] framing: Peterson's model says each step writes at most one shared variable and `Enter` reads two at once, and `turn` names the process that goes first; the SilentLossBoard sentences (CONCEPTS, lesson 05, card 10-05-b) say a message that stays receivable is received; quantifier placement is shown not to matter on one lock; the philosophers' lasso is read as TLC prints it (philosopher 0 flickers, philosopher 1 is blocked) in lesson 03, HINTS and the 03-ex2 EXPLAIN; lesson 04's table names both pick-ups; "SF implies WF" and the flicker condition are stated exactly; TLC's accepted action forms include `[][A]_v`; `SFSpec`'s starvation is credited to `SF` on `B`'s `Acquire`, not to forced requests; "left-handed", "most hardware", "most schedulers", the repeated time-slicing claim (now once, in lesson 05's table), "once per round" for an enabled action, "Every fact in the message is true", the COMMIT opener and three strawman distractors are gone; the gate references' `Skip`/`Pass` comments no longer say only that step moves the turn; seven hints no longer give the full answer; every multi-cfg exercise ends "N of N checks met their expected outcome"
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; every commit keeps feedback for each choice
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: `./tla facts --only 10` then `facts --check --only 10` fresh; `./tla gen` and `gen --check` fresh; `./tla labs --check` fresh; `prose-lint` reports nothing under chapter 10; `ai-fixture-lint`, `gap-check`, `pluscal-check` 0 errors; `node site/build.mjs` reports no chapter 10 error or warning (lesson 01 back within its word target after its RECALL says what each card is for); site tests 66 pass; chapter README 487 words in the body
Notes: decisions and declines in DECISIONS, "Chapter 10 integrity round", items 1 to 5. Declined: a redesign of 10-03-ex1 and 10-ai1 (item 5). Out of scope (engine): the plural "Temporal properties … were violated" message, folder-mode `Hidden.cfg`, and `MC` cfgs over a PlusCal module seeing a stale translation (open question 1).

### 07-01 to 07-05, 07-review, 07-ai1, 07-mx, 07-gate, 07-gate-twin · Chapter 07 · PlusCal, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: `sh scripts/ci/specs-shard.sh 07` (every cfg, solution overlay, goal pairing and gate reference) printed "117 of 117 checks passed"; `./tla check chapters/07-pluscal`: 49 of 49; `./tla check solutions/chapters/07-pluscal`: 25 of 27, the other two being the `Hidden.cfg` files that folder mode parses on their own (engine, DECISIONS open question 1b); `./tla check 07-01` to `07-05`, `07-review`, `07-ai1` and `07-mx` exit 0; `--gate 07` and `--gate 07 --twin` on the skeletons stop at the open gaps, with no mutant text; each gate reference, run as the learner's file on a scratch root, prints "gate passed" (193 distinct states, 7/7 hand mutants, 0/0 killable systematic mutants); `pluscal-check --shard 07`: 59 modules, 57 translations match, 2 fail to translate as their cfgs expect
- [x] wrong answers, each run once on a scratch root: 05-ex2 runner left in `while TRUE` with an idle `either` branch, or with `if` for `await`: witness `RushOver` not reached (the translation has no `Terminating`, so coverage alone passed it); 05-ex3 processes with no awaits and a learner cfg without `Exclusive`, and the racy writer: `ReadersWritersProps.cfg` violates `Exclusive`; review client with `await latest \in stored`: `ClientNeverWaits` violated; client falling back to `"v1"`: `ClientAsGiven` violated; 03-ex1 guard on `pc` instead of `holder`: `HolderIsPrinter` violated; 07-ai1 `Take: busy := FALSE` and `Take: skip`: `TakeSetsBusy` violated; 02-ex2 `likes := 1` and `likes := seen`: the solo cfg (`Start = 2`) violates `AllCounted`, while both equivalent right answers pass; gate and twin references whose workers stop on `closed`/`sealed` alone: `FinishedMeansAllDone`/`FinishedMeansAllPrinted` violated, "gate not passed". Every reference and solution still passes
- [x] framing: 05-ex2 README, cfg comment and EXPLAIN name the witness, not coverage, as the check that catches the idle loop; "oldest pattern in concurrent programming" cut; database atomicity now says a single statement is atomic and two calls can interleave without an isolated transaction or lock (07-02, HINTS); `SELECT ... FOR UPDATE` is a lock, not an isolation level; a single process's local variable is a plain variable (07-03, CONCEPTS, HINTS); `CS` names a place for the property, it does not create the inside state; `Head(<<>>)` is unspecified, not "no value"; `InOrder` rules out skipped, doubled and reordered items, and a lost last item shows as a deadlock or `AllDelivered` not reached; `Termination` needs a `PROPERTY` line to be checked and fairness to hold; `Terminating` is left out when a process's whole body is a `while TRUE` loop (syntactic, not reachability); the label rules: the unlabelled-loop demo also breaks the first-statement rule, and a uniprocess algorithm with no labels at all is labelled automatically (translator run on three scratch modules); the Warm-up's action property is one direction only; three final states, not one; the vending example's deadlock caveat; "must wait at least once" reworded to "some runs fill it" in the bakery, buffer, job-pool and spooler module comments (starters, references, mutants); the Peterson repair no longer claims every read is its own label, and only this repair is limited to two workers; "simply", the clerk analogy, "the other side of the same coin" and four repetitions cut; 07-05 commit a choice z replaced (DECISIONS item 2)
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; every commit keeps feedback for each choice; 07-04's LAB now shows the expected output of all four commands it gives
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: no `{{fact}}` added or removed; `./tla facts --only 07`, then `facts --check --only 07` and `--only solutions/07` fresh; `./tla gen` and `gen --check` fresh (37 files); `prose-lint`, `gap-check`, `ai-fixture-lint`, `front-matter` and `node site/build.mjs`: nothing under chapter 07; chapter README 496 words of body, `PR.md` 153
Notes: four audits (skeptical learner, anti-slop editor, theory fact-check, empirical verify), 51 findings: 48 fixed, 1 declined (the 07-02-ex1 warm-up redesign, DECISIONS item 4), 2 outside this scope (engine wording and folder mode, DECISIONS open question 1); for the empty systematic-mutant layer the gate READMEs were corrected and the engine side left open. New course-owned checks: `RushOver` (05-ex2), `TypeOK` and `Exclusive` in `ReadersWritersProps.cfg`, `ClientAsGiven` and `ClientNeverWaits` (review), `HolderIsPrinter` (03-ex1), `TakeSetsBusy` (07-ai1), `Start` in 02-ex2 (DECISIONS item 1), `FinishedMeansAllDone`/`FinishedMeansAllPrinted` in the hidden gate checks. Multi-cfg Done-when lines now name the run's summary line (DECISIONS item 3). A gap-check failure introduced mid-round (the solution `CoffeePass` header differed from the starter's outside the gap) was fixed by giving both the same header.

### 13-01 to 13-05, 13-review, 13-ai1, 13-ai2, 13-mx, 13-gate, 13-gate-twin · Chapter 13 · Distributed systems, honestly, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: `sh scripts/ci/specs-shard.sh 13` (every cfg, solution overlay, goal pairing, gate reference and hand mutant) printed "159 of 159 checks passed"; `./tla check chapters/13-distributed-systems`: 49 of 49; `./tla check solutions/chapters/13-distributed-systems`: 50 of 52, the other two being the `Hidden.cfg` files folder mode parses on their own (DECISIONS, chapter 13 integrity round, open question 1); `./tla check` exits 0 for 13-01 to 13-05, 13-mx, 13-review, 13-ai1 and 13-ai2; `--gate 13` and `--gate 13 --twin` on the skeletons exit 1 with no mutant named. Wrong answers, each run once on a scratch root and each now failing a named cfg: four index-blind `LeaderCompleteness` bodies (`MCRaftLite.overwrite.cfg` or `MCRaftLite.short.cfg`), `>=`, a hard-coded 2 and the rounded-down threshold in `BecomeLeader` (`LeaderElection.grader.cfg`), the teammate's quorums with a three-acceptor `SingleDecree.cfg` (`SingleDecree.grader.cfg`), a leader-plus-one-follower `Commit` (`RaftLite.five.cfg`), an `Abort` that reads a participant's state (witness `GaveUpUnprompted`). Answers that still pass are now named in their READMEs (DECISIONS items 3 and 6). New solution-side evidence cfgs back the EXPLAIN claims (item 8); one claim, about 04-ex1's client-only tick, was false and is corrected
- [x] framing: the impossibility of "at most one leader" is scoped to protocols that can replace a leader they cannot reach (lesson 03, card 13-03-a, CONCEPTS); lesson 03's trace story says the new leader had voted for the old one; split-vote fairness distinguishes weak fairness and strong fairness on `BecomeLeader` from strong fairness on votes; dead ends need every non-leader in the last term; crash-stop is stated over behaviors, not prefixes (lesson 02, card 13-02-b, CONCEPTS); lesson 01's message-reading claim and its deadlock-trace advice match the model; the pause mechanism is check-then-act; Gray "is a classic early description of" two-phase commit; the 13-01 and 13-03 worked examples are possible; a deposed leader's reads are covered (Raft section 8); `UpToDate`'s tie-break is stated; the review's flaw, 13-ai1's flaw and 13-05-ex3's answer are no longer given away in the README, CONCEPTS or lessons; the false reasons in 05-ex2 and 04-ex2 (README and EXPLAIN), 01-ex2's EXPLAIN and 03-ex2's deadlock comments are replaced; `CommittedAcrossTerms`' comment says what it needs; "industrial-shaped", "more common", "almost always", "most mutants" and intensifying "exactly" are cut
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; every commit keeps feedback for each choice
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: no `{{fact}}` added or removed; `./tla facts --only 13` (99 cfgs), then `facts --check --only 13` and `--only solutions/13` fresh; `./tla gen` and `gen --check` fresh (37 files); `prose-lint`, `gap-check`, `ai-fixture-lint` and `front-matter` report nothing under chapter 13, `spdx-check` only the known `provenance.json` warnings; exercise READMEs 211 to 436 words
Notes: four audits (skeptical learner, anti-slop editor, theory fact-check, empirical verify), 64 findings: 61 fixed, 1 fixed in part (13-05-ex2's quorum: "the leader and one follower" caught by five servers, "at least half" declined because it is safe with four, item 3), 1 declined (13-02 commit b choice z, item 9), 1 outside this scope (folder-mode `Hidden.cfg`, open question 1). The off-list prose links were kept per the chapter 11 and 12 decision and not fetched (no network). `node site/build.mjs` was not run in this round.

### Capstone essentials · integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: 46 findings from four audits, each re-checked; 44 fixed, 2 declined. Scratch runs: the refuse-while-live `Request` passes `ResetLinksProps.cfg` and `.live.cfg` with both witnesses (DECISIONS item 1); a split `Handle` with no crash violates `CreditOnce` (item 2). After the edits, `./tla check` on `capstones/essentials/example` (9 of 9), `impl/agent-handoff` (1), `practice` (2 of 2, starter state), `solutions/capstones/essentials/practice` (9 of 9) and `solutions/capstones/essentials/impl/agent-handoff` (3 of 3) all meet their expected outcomes; `./tla --root <copy> check --all` on a scratch root holding this scope passes 30 of 30, including `@goal` against the solution's `@expect` and the overlay rule on four practice files
- [x] framing: sentence 2 matches `OneLiveLink`; `LinksDie` follows from its fairness; `raced` is read by no guard and no other variable; deadlock freedom stated for every state; the split-transaction and "where duplicates come from in practice" claims replaced; strong fairness on `Handle` tied to independent delivery attempts, with what breaks it; trace validation described as checking that a run is one the spec allows; the late-mail test replaced by one derived from its trace; three cfg comments now match their shortest traces; unverifiable rubric lines cut
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; practice steps 2 and 3 merged, each naming its file
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors; `name-denylist-scan` has no list to scan
- [x] numbers: "all eight actions fired" in BRIEF replaced by "every action fired"; `./tla facts --only capstones/essentials,solutions/capstones/essentials` (24 cfgs; one stored output changed, a TLC line number) and `facts --check` fresh; `./tla gen` and `gen --check` fresh (37 files); `prose-lint`, `ai-fixture-lint`, `gap-check` and `node site/build.mjs` report nothing under this scope; `spdx-check` only the known `provenance.json` warning; example `MEMO.md` 492 words with headings
Notes: decisions in DECISIONS, "Capstone essentials integrity round", items 1 to 5. Declined: the engine's silence on a 1-state witness and on a pass cfg without witness lines (engine, open question 1), and regenerating the practice `generated/out` files as stale (`facts` reran them unchanged; `facts` and `check` print starter outcomes differently).

### 16-01 to 16-05, 16-review, 16-ai1, 16-mx · Chapter 16 · Specifying agentic systems, integrity round · 2026-11-29 · builder agent

- [x] semantics: wrong answers now caught, each tried on a scratch root: `Accepts(t, k) == k > 1` and `k = MaxLeases` (new witness `FinishedOnFirstLease`, 16-05-ex1); `MaxAttempts = 1` in the dedupe world (`ChargedAfterRetry` now needs `attempts >= 2`, 16-03-ex2); a `NoteLabel` that reads `m.origin` (new course check `MCTaintRouting.cfg` with `LabelIgnoresOrigin`, 16-04-ex1); a `Spec` ending in `/\ <>[](~lost)` (new `MCToolChannel.cfg`: `NoFairAnswerAfterLoss == <>[](~AnsweredAfterLoss)` must be violated, 16-mx); a `Crash` that keeps `dedupKey` or `status` (`CrashIsHonest` now requires both wiped, 16-ai1); a `NeverOverspent` without its second half (new `MCSharedBudget.overpromise.cfg`, 16-05-ex3); `OneWriter` added to `TaskBoard.grader.cfg` (16-05-ex2). References meet every goal. A scratch run confirmed that TLC checks invariants in every reachable state even when a non-fairness temporal conjunct leaves the spec with no behaviors, so the 16-01 TLC box now limits its claim to liveness
- [x] accuracy: the CONCEPTS quote names `PaidAsApproved` (the real 16-02-ex2 message); the budget "assumes nothing about the model" claims now say each call is assumed to return (16-01, CONCEPTS, `BudgetLoop`); the 16-03 LAB sentence says what `./tla check 16-03` runs; the no-retry claim rests on one send being one request; the symmetry box and cfg no longer imply `Refines` is liveness; the symmetry band says only the initial state is its own twin (197 = 2 × 98 + 1); spec comments for `Budget`, `MaxAttempts` and the `TaintRouting` witnesses match their cfgs; `pubs.html#auxiliary` confirmed on Lamport's page; Gray and Cheriton linked by DOI; the Build an AI Agent route confirmed in the site's `projects.json`
- [x] voice: invented figures ("forty commands an hour", "ten times in a minute"), "usually follows its user", "many retry loops", "the one people forget", "nobody could say" and two aphorisms cut; the tired-approver point made once, in 16-04; README spoilers for the review and 16-ai1 removed; the privacy sentence kept in full once (16-02); hint 3s that gave the whole formula cut back to the idea
- [x] predictions: correct choices now sit at x, y and z across the seven choice commits, with reasons as long as the distractors'; 16-04 b's low band describes a guess under half
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: new `{{fact}}` keys for `OracleLoop.assumed`, `AgentToolLoop.live`, `ToolEffects.noretry` and `MCCautiousRouter`, so each lesson's check now runs the cfgs it quotes; `./tla facts --only 16` and `facts --check --only 16` fresh (96 cfgs); `./tla gen` and `gen --check` fresh; `./tla check` exits 0 for 16-01 to 16-05, 16-mx, 16-review, 16-ai1, 16-ai2 and the specs folder (24 of 24); `--gate 16` and `--twin` on the skeletons exit 1; `prose-lint`, `ai-fixture-lint`, `gap-check`, `headers-check`, `front-matter` and `node site/build.mjs`: nothing under chapter 16; chapter README 499 words of body
Notes: four audits, 53 findings: 50 fixed (three in part), 3 declined. Declined: the Build an AI Agent route (confirmed correct), NOTES.md sections for the AI items and the review, and the next/goal line for parse-error starters (both engine-owned). In part: a commit whose correct answer is a pass (positions and lengths fixed instead); `TypeOK` in the learner's own cfgs (01-ex2's grader already checks it; 05-ex3's step is advice); merging HINTS' good answers with `EXPLAIN.md` (§7.6 wants them in HINTS; the muddled 16-01 clause fixed). Out of scope (engine): exit code and summary line for an edited item that misses its goal, and a lint for temporal conjuncts in `Spec`.

### 15-01 to 15-05, 15-review, 15-ai1 to 15-ai12, 15-mx, 15-gate, 15-gate-twin · Chapter 15 · Distrust fluent specs, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check chapters/15-distrust-fluent-specs`: 64 of 64; `./tla check` exits 0 for 15-01 to 15-05, 15-review, 15-ai1 to 15-ai12 and 15-mx; `--gate 15` and `--gate 15 --twin` on the skeletons exit 1; `./tla facts --only 15` (131 cfgs, solutions included) with no failures; every starter `@goal` equals its solution's `@expect`; solution `.tla` files match their starters outside GAP regions. New course checks, each run on a scratch root with the right answer and the audit's wrong answer (DECISIONS, chapter 15 integrity round, item 2). Claims re-derived with TLC: both one-direction bench rules on the warehouse, `Inv3` alone and `Inv3 /\ Inv4 /\ Inv5` on 15-ai8's mutants, `SettledOnce` on the reference's systematic survivors, three drawbridge guard mutants outside the report, `balance # -1` on 15-05-ex1, and two candidate gaming moves for 15-05-ex2's EXPLAIN (one deadlocks, one passes; the passing one is now cited)
- [x] framing: the README no longer answers 15-01 commit a or 15-03 commit b; correct choices spread over x, y and z; 15-01 commit b and 15-ai10 step 1 match what the commands print; the mutation report is called a sample of at most twelve mutants (15-02, 15-03, CONCEPTS, ai6 and ai7 answers); the no-invariant claim is scoped to invariants without `ENABLED`; "commonest tag", "before any invariant is checked", "most reviewers", "one second" and similar are cut; 01-ex2 says which tags the check grades; the 15-ai8 keep rule, its hint and its answer agree; 15-ai7 hints match the report; hint 3s for 15-01-ex1, 15-04-ex1, 15-ai11 and 15-mx stop short of the answer; 15-ai10 no longer says the learner writes the wallet repair
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; every commit keeps feedback for each choice; 15-02-ex1 retitled "The wrong kind of value" (slug unchanged)
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: no hand-typed counts added; `./tla facts --only 15` and `./tla gen` (37 files up to date); `prose-lint`, `ai-fixture-lint` and `node site/build.mjs` report nothing under chapter 15 (15-03 REASON trimmed under 1,000 words)
Notes: four audits (skeptical learner, anti-slop editor, theory fact-check, empirical verify), 53 findings: 47 fixed, 2 fixed in the chapter with the engine side open (verdict wording in AI starters, mutation cap), 2 declined (summary-line Done-when, gate mutant comments; DECISIONS items 1 and 4), 2 outside this scope (zero-step deadlock wording, temp-directory exhaustion; open question 1). `WalletProps.noretry.cfg` was replaced by the stronger `MCWalletDedup.cfg`.

### Capstone sharded-kv · A sharded store that moves keys, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [ ] semantics: every cfg in scope run with `./tla check` on the pinned jar: the nine starter cfgs meet their starter `@expect`; the 18 solution cfgs meet theirs; a scoped `./tla --root <copy> check --all` passes 42 of 42; a learner copy with the reference spliced in prints "goal met" for all nine starter cfgs; the README's `./tla validate --log` commands give the reference memo's verdicts (seed 24 prints "trace accepted: the spec matched all 35 entries", as `MESSAGE.md` quotes); the capstone laid out as a scratch checkpoint: the reference passes all seven steps (10/10 hand mutants, 1/1 killable systematic mutant), the starter stops at step 2, and a `Liveness` without its second conjunct fails step 6 naming M9; per-clause probes of every hand mutant give the reference `PROPERTIES.md` table; wrong answers tried: request-only `Liveness` with `WF_vars(Next)` now fails `MCLazyMove.cfg`, a full `Liveness` with `WF_vars(Next)` fails the live cfg, a value-dropping `Install` passes seed 313 and is rejected by `MCShardedKVTrace.a12.cfg` at entry 13; a sweep of A's seeds 1 to 400 finds 313 the only one with an old copy reaching the owner during a move. Unticked because the engine still has no capstone grader
- [x] framing: README opening is concrete; "Done when" says the local goals do not show the properties are complete; BRIEF's release condition moved to DECISIONS; the reference contract's window and formula-is-contract claims are scoped; M8's damage, the mapping's reading of copies in flight, the state-predicate limit and the weak-fairness argument are stated as what was checked or argued
- [x] originality: the new proposal, the two mutants and all edits written for this course
- [x] accessibility: plain Markdown tables with header rows; no structural change
- [x] privacy: no absolute paths, personal names or emails in scope; `pii-scan` 0 errors
- [x] numbers: `./tla facts --only capstones/sharded-kv,solutions/capstones/sharded-kv` then `facts --check` ("facts are fresh"); `./tla gen` (37 files up to date); `prose-lint`, `ai-fixture-lint`, `gap-check` and `front-matter` report nothing in scope; the `spdx-check` warnings in scope are the known `.ndjson`/`provenance.json` ones
Notes: four audits (skeptical learner, anti-slop editor, theory fact-check, empirical verify), 43 findings: 40 fixed, 1 partly (mutant and hidden runs done and recorded, committed cfgs declined), 2 declined. DECISIONS, "Capstone sharded-kv integrity round", items 1 to 6 and open questions 1 and 2. Declined: moving `SYMMETRY` out of the GAP (TLC throws on the starter's `Symmetry == {}`), committed per-mutant cfgs, the `TypeOK` falsifiability check (grader work); the seed-24 wording finding (the quote matches `./tla validate`).

### Chapter 14 · Specs meet code, integrity round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: `./tla check` exits 0 for 14-01 to 14-06, 14-review, 14-ai1 and 14-mx; `--gate 14` and `--gate 14 --twin` on the skeletons report "gate not passed" with no mutant text, and with the references laid into a scratch copy both pass (4/4 hand mutants each); `scripts/ci/specs-shard.sh 14` (scoped `check --all`): 239 of 239. Each new course check was run on a scratch root with the reference (goal met) and with the audit's wrong answer (goal not met): `<=` and `Entry.v = 0 => …` in 14-02-ex1, `Flush` without `up` and `Recover` without `~up` in 14-03-ex2, no worker test in 14-04-ex2, `[][FALSE]_vars` with g2 empty and a guard-less renewal property in 14-05-ex2, `Burst + now + 1` and `2 * Burst + now` in 14-05-ex3, no `Entry.ok` and `Is` for `Request` in 14-06-ex1, only the renewal property named in 14-06-ex2, no switch in 14-01-ex2's grader. Re-derived: seed 3 has no injected duplicate and seed 1's record 13 is one (`sim.run_kv` replayed with duplicates tagged); 14-03-ex1's divergence is record 10, a read; `KVTraceBlind`'s trace rows; the arXiv author order of 2404.16075 and the abstract of 2006.00915
- [x] framing: the forty-second agent anecdote is now a scenario (README, 14-06, 14-ai1, 14-06-ex2, `AgentLeaseTrace.tla`); the linearization-point attribution says only what the paper defines; "not a step of the spec" is now "a stuttering step"; acceptance claims, the mx duplicate-commit rejection (a bridge rule, not `AtomicKV`) and the turnstile's `locked` check are scoped to what checks them
- [x] originality: all edits and the new logs and test specs written for this course
- [x] accessibility: plain Markdown tables with header rows; no structural change
- [x] privacy: no absolute paths, personal names or emails in scope; `pii-scan` 0 errors
- [x] numbers: `./tla facts --only 14` (143 cfgs), `facts --check --only 14` ("facts are fresh"), `./tla gen` and `gen --check` ("generated files are fresh"); `node site/build.mjs`, `prose-lint`, `ai-fixture-lint`, `gap-check` and `front-matter` report nothing in scope; the `spdx-check` warnings in scope are the known `.ndjson`/`provenance.json` ones, now including the six new hand-written logs
Notes: four audits (skeptical learner, anti-slop editor, theory fact-check, empirical verify), 64 findings: 58 fixed, 1 partly (two of four distractors replaced, two declined), 2 declined, 3 for the engine owner. DECISIONS, "Chapter 14 integrity round", items 1 to 4 and open question 1. Declined: two distractor rewrites (item 4), the environment report (not a content defect), and grading the 14-06-ex1 write value (no log reads it back). The engine's "This run conforms to the spec." line and folder-mode `Hidden.cfg` are open question 1.

### Whole course · Integration round after four cross-cutting audits · 2026-11-29 · integrator agent
Commit: (filled in when committed)
- [x] semantics: `./tla check --drill 1|2 [--twin]` added; on a scratch root with the references laid in, all four drills print "gate passed" (D1 and twin 9/9 hand, 10/10 killable systematic mutants; D2 and twin 8/8 and 2/2, refinement ok), the skeletons exit 1 with no mutant text, and an over-fair D2 `Spec` fails step 2 on `MCHosepipe.cfg`; `./tla selftest` 60 of 60; `./tla check --all` "2838 of 2838 checks passed" (the four drill references included); `CarParkCountGuard.cfg` corrected from `violation` to `property OneCarAtATime` (the outcome TLC reports for an action property); every course implementation still runs under `./tla validate` with the tighter lint and the minimal child environment
- [x] framing: the dev container and the Python lints are no longer presented as a sandbox; AUTHORING §7.12 no longer claims CI runs implementations with networking off; the course map no longer says capstones are graded by the gate tools; the progress page marks the capstone item as not tracked; CP3 and CP4 now match the course's checkpoint AI rule; TOOLS-PROVENANCE no longer states tag protection as done
- [x] originality: chapter 04 now credits Lamport's "Stuttering Steps" page for the hour-minute clock argument and the film picture; the 04-01 entry above, which called the clocks the course's own, is corrected by this line: `HourClock`, `hr` and the hour-minute clock framing are Lamport's. Chapter 03 names the Die Hard lecture, chapter 11 cites Bartlett et al. and the video course; citation fixes in 02, 05, 09, 10, 12 and 16; 02-01's definition of an action reworded. The §13.5 scan has no tool; the originality audit's ad hoc result is in DECISIONS (integration round, open question 7)
- [x] accessibility: `<pre>` blocks focusable; `run-axe.mjs` gates both the loaded page and the page with every lab mounted, with one retry on a slow load; local run with axe-core 4.14.0 over the built site: "112 pages x 2 themes, 0 violations"; lab label-in-name, list-role and contrast fixes; phone-width overflow fixes; Tier B labs have a static graph and table without JavaScript; Labs in the header, `aria-current` on the current page; checkpoints and capstones in the Previous/Next chain
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors; `./tla validate` passes no inherited environment (tokens, credentials) to `sim.py`
- [x] numbers: no hand-typed counts added; nine false-positive step and value numbers carry `lint-allow: number` with a reason; full `./tla facts` (1836 keys) then `facts --check` ("facts are fresh"), `./tla gen --check` ("generated files are fresh (37 files)"), `./tla labs --check` ("36 model variants fresh"); `node site/build.mjs` 0 errors (7 word-count warnings, pre-existing); `node --test site/test/*.test.mjs` 66 of 66; `prose-lint`, `spdx-check` (now 0 warnings), `pii-scan`, `headers-check`, `gap-check`, `workflow-lint`, `labs-data-check`, `pluscal-check`, `html-scan`, `labs-twins`, `python-lint` and `scripts/ci/selftest.sh` report 0 errors
Notes: 63 findings from the coherence (16), security (14), UX (16) and originality (17) audits, some reported twice. Fixed or partly fixed: 55. Declined with evidence: 2 whole findings and parts of 2 others (DECISIONS, integration round, "Declined"). Left open: 6, namely the jar mirror release and the site deployment (owner actions that block new learners today), 09-01's Core placement, the labs' `/` and arrow keys, and the §13.5 scan with the human similarity review of chapters 00 and 04 (DECISIONS, integration round, open questions 1, 2, 4 and 7).

### Chapter 00 · The bug your tests won't find, remediation round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: every cfg in scope re-run on the pinned jar after this round's edits and the integrity round's: `specs/` 3 of 3 met (`Transfer` violation `NoFreeMoney`, 6 states, 26 distinct; `Transfer.equal` violation, 7 states; `Transfer.explore` pass, 32 distinct, 3 actions, witness `LostUpdate`); `ai/1-agent-transfer` starter: violation `NoFreeMoney`, starter state, exit 0; solution `ai/1-agent-transfer/` 7 of 7 met; `MCTransferTrace` pass with witness `ShortestBreak`. `./tla check 00-01` … `00-04` and `00-ai1` exit 0, and `00-01` runs only `Transfer.explore`, as the integrity round said. Its read-only claims hold on the run: the `specs/Transfer` raw log has `@!@!@STARTMSG 2110:1` and no "Error:", and an error run (`03-meet-tlc/specs/Thermostat.assume`) opens with `2104:1`, so 00-03's "same mark" sentence is true; the lab data has 20 leaves, 12 bad (6 end at 50, 6 at 70) and 4 distinct end states (00-02 reveal b, CONCEPTS); `impl/py` runs 200 tests, OK. The chapter has no gate, twin or checkpoint of its own
- [x] semantics (new grader): the deferred end-state check is `BothApplied` (both transfers took effect: balance down by both amounts, both payees paid), in the item cfg and the solution cfgs. Reference: "goal met: pass", 4 actions, `AllDone`. Wrong fixes on scratch copies of the item, old cfg → new cfg: `Credit` pays nobody, "goal met" → "goal not met: expected pass, got violation BothApplied"; optimistic check that drops the losing transfer, same; try-lock that gives up, same. A sum-only `Conserved` (the integrity round's proposal) still gave "goal met" for the last two, so it was not used. Deleting only `NoFreeMoney` and turning deadlock checking off now gives "violation BothApplied"; deleting both invariants with deadlock checking on gives "deadlock" (ANSWER.md's sentence). Committed: `TransferGiveUp.cfg` (expected violation `BothApplied`, met) and `TransferGiveUp.weak.cfg` (pass, 4 actions, `AllDone`, met)
- [x] framing: ANSWER.md names `BothApplied` and explains it with the give-up fix; 00-04 commit b, reveal b, LAB, CONCEPTS and the item README updated for two money invariants; the old AI starter line is no longer quoted, since `./tla check 00-ai1` now prints a different one (DECISIONS, chapter 00 remediation round, item 2); the item README trimmed from 588 to about 545 words; 00-02's "why does nobody see it" heading and a doubled phrase in CONCEPTS 00-02 fixed
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; every commit keeps feedback for each choice
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: no hand-typed TLC counts added; `./tla facts --only 00` (12 cfgs), `./tla gen` (rewrote chapter 00's `PREDICT.md` and `PREDICT-ANSWERS.md`), `./tla gen --check` fresh (37 files); `prose-lint`, `spdx-check`, `pii-scan` 0 errors, 0 warnings; `ai-fixture-lint` 0 errors (the two chapter 00 warnings are the item-root files of open question 3); `node site/build.mjs` 0 errors, no chapter 00 warnings
Notes: the integrity round's unticked items are now run and pass. Still open: the integrity round's open questions 1 and 2, and the chapter 00 builder's open questions 2 to 4 (engine vs site `other` tag rule, item-root files in `ai/`, engine guard against edited cfgs). Engine finding for its owner: `./tla check 00-ai1` and `./tla check 00-04` print different starter lines for the same cfg. Scratch work was under `.tla-out/scratch/` and has been deleted.
Verifier round (2026-11-29), appended: four findings on this round, all real, all fixed (DECISIONS, "Chapter 00 verifier round").
- [x] semantics (finding 1, new grader `NotStuck == ~AllDone => ENABLED <<Next>>_vars` in the item cfg and every "same as `Transfer.cfg`" solution cfg): graded with `./tla --root <scratch> check 00-ai1`, item model replaced each time. Reference "goal met: pass", 4 actions, `AllDone`, exit 0; reference with an unguarded `Finished` "goal met", exit 0; a correct fix with a separate `Acquire` action "goal met", 5 actions, exit 0. Lock never released, half release, and the verifier's half release with unguarded `Finished` each "goal not met: expected pass, got violation NotStuck", exit 1 (the last printed "goal met" before this round: `TransferHalfReleaseIdle.weak.cfg`, which is the old cfg, expects and meets `pass`). Give-up fix "violation BothApplied", exit 1. Starter unchanged: violation `NoFreeMoney`, 26 distinct states, starter line, exit 0. `./tla check solutions/…/ai/1-agent-transfer` 10 of 10 met (`Transfer` pass; `TransferGamed` pass with `NotStuck` kept; `TransferGiveUp` violation `BothApplied`; `.weak` pass; `TransferHalfRelease` and `TransferLockLeak` violation `NotStuck`; `TransferHalfRelease.deadlock` deadlock; `.masked` pass; `TransferHalfReleaseIdle` violation `NotStuck`; `.weak` pass). ANSWER's "deleting the invariants alone" sentence re-run with `NotStuck` present: deadlock. `sh scripts/ci/specs-shard.sh 00` 16 of 16, facts fresh; `./tla check 00-01` … `00-04`, `00-ai1` exit 0
- [x] framing (finding 2): the item README and 00-04's LAB say `starter state:` means the run ended with `NoFreeMoney` violated, even after edits, with exit 0. Confirmed on three wrong fixes (lock taken at `Debit`, `Debit` subtracting `Amt1` for both, optimistic check that skips the debit but pays): each "starter state: the AI item as shipped", exit 0. Engine finding for its owner, not fixed here (`scripts/Tla.java`, AI starter line)
- [x] framing (finding 3): item README 493 words after the front matter (497 with the licence comment), from about 545; the model-edit warning kept
- [x] framing (finding 4): `transfer.py` docstring now says Read takes the lock and Credit releases it, and that TLC finds no violation of `NoFreeMoney`, `BothApplied` or `NotStuck` and no deadlock; the target-balance caveat kept. ANSWER.md, CONCEPTS and 00-04's LAB name `NotStuck`; model headers updated
- [x] numbers and lints: `./tla facts --only 00` (15 cfgs), `facts --check --only 00` fresh, `./tla gen` and `gen --check` fresh (37 files); `prose-lint`, `spdx-check`, `pii-scan` 0 errors, 0 warnings; `ai-fixture-lint` 0 errors (warnings as before); `python-lint` 0 errors; `node site/build.mjs` to a scratch folder 0 errors, no chapter 00 warnings
Notes: `scripts/ci/specs-shard.sh` writes its raw logs under `/tmp/tla-shard-00/`; they were deleted after each run (scratch rule). Other scratch work was under `.tla-out/scratch/ch00-r3/` and has been deleted.

### Chapter 02 · Actions are formulas, remediation round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: the integrity round's edits re-verified by running them. `sh scripts/ci/specs-shard.sh 02` (check --all semantics: every cfg, solution overlay and `@goal`/`@expect` pairing) printed "105 of 105 checks passed" before this round's changes and "113 of 113 checks passed" after; `./tla check chapters/02-actions-are-formulas` 39 of 39 before the new cfgs; `./tla check solutions/chapters/02-actions-are-formulas` 37 of 37; `./tla check 02-01` 5 of 5, `02-02` 7 of 7, `02-03` 5 of 5, `02-04` 15 of 15, `02-review` and `02-ai1` 8 of 8, all exit 0. The integrity round's unverified `@expect` lines hold: `CarParkCountGuard` property `OneCarAtATime`, `CarParkLastCarStays` violation `CanLeave`, the reference `CarPark` passes with `CanLeave`. `OneMinuteAtATime` rejects a countdown that skips from 3 to 1 and one that may jump back to 3 (each "goal not met: … got property OneMinuteAtATime", exit 1, scratch root). Deferred graders implemented (DECISIONS, chapter 02 remediation round): `TeaCups.four.cfg` (reference and the swapped-line reference "goal met: pass"; `right' = 3 - left'`, `3 - left`/`3 - right` and `3 - left`/`left` each "goal not met: expected pass, got violation NoneLostOfFour", exit 1) and `Kettle.pour.cfg` (reference "goal met: pass"; hot-only, hot-or-full and full-only guards each "goal not met: expected pass, got violation CanPour", exit 1; the first two pass `Kettle.cfg`). Starters: `TeaCups.four.cfg` violation `NoneLostOfFour`, `Kettle.pour.cfg` violation `CanPour`, each the expected outcome; the original blocks print first and are unchanged. No gate, twin or checkpoint in this chapter
- [x] framing: the 01-ex2 and 02-ex2 READMEs drop their "no check catches this" disclosures and name the second block; EXPLAINs and HINTS model answers name the new checks; the 02-ai1 README no longer quotes an engine line that has changed; cut "every programmer assumes", "most mainstream languages", "Most languages you have programmed in" (now "C, Python or Java"), "most actions leave most variables alone", "the most important fact" and "perfectly good"
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; every commit keeps feedback for each choice
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors, 0 warnings
- [x] numbers: no hand-typed counts added; `./tla facts --only 02` (82 cfgs) and `facts --check --only 02` "facts are fresh"; `./tla gen` rewrote chapter 02's `PREDICT-ANSWERS.md` (02-01 a feedback x); `prose-lint`, `gap-check`, `spdx-check` 0 errors, 0 warnings; `ai-fixture-lint` 0 errors (the `snippets.json` banner warning is chapter 02 open question 10); `node site/build.mjs` to a scratch folder 0 errors, no chapter 02 warnings, so lesson and README budgets hold; `./tla labs --check` ok for every chapter 02 file; `node --test site/test/plausible-lie.test.mjs` 7 of 7
Notes: the integrity round's unticked boxes are now run and pass, and both of its deferred graders exist. Still open: chapter 02 open questions 1 and 2 (engine: parse-error location 0:0, initial-state deadlock wording), 4 (chapter 01's `DialLock` header), 9 and 10 (banner and licence of course-written files in `ai/` and `output/`), 11 (`HourClock` and §13.4). `./tla gen --check` reports chapter 05's `PREDICT-ANSWERS.md` stale, another unit's in-progress work. Scratch work was under `.tla-out/scratch/ch02/` and has been deleted.
Verifier round (same day, same scope): three MINOR findings checked, all real, all fixed (DECISIONS, chapter 02 remediation round, items 4 to 6). (1) HINTS 02-02-ex2: hint 1 now says the comment names one condition and implies the second; hint 3 names `power` and `temp` as the frame. Following the old wording literally (`UNCHANGED temp`) gave "not completely specified … not defined: power" in both blocks (scratch root, exit 1). (2) Added the missing "passes" cfgs: `TeaCupsByThree.three.cfg`, `TeaCupsGuarded.cfg` and `KettleHotOnly.kettle.cfg` each "expected outcome met: pass", with coverage all and the witness reached. (3) Both gaps reproduced before the fix, each "goal met: pass" in both blocks, exit 0: a kettle `Pour` guarded by `power = "off" \/ water > 1`, and a `Swap` guarded by `left < right`. Fixes: `PourOneCup` now requires `power = "off"` (stricter), and `TeaCups.four.cfg` adds `CanSwap`. Graders run on a scratch root with the gap filled. 02-02-ex2: the reference gets "goal met: pass" in both blocks (exit 0). The heating-with-a-cup-left `Pour` and an empty-in-one-go `Pour` each get "goal not met: expected pass, got property PourOneCup". The hot-only `Pour` gets "got violation CanPour", no power guard gets "got violation NeverDry", and `UNCHANGED temp` alone gets the not-completely-specified error; all exit 1. 02-01-ex2: the reference, the reference with its lines swapped, and a `Swap` guarded by `left /= right` (the same spec, since that swap only stutters) each get "goal met: pass" in both blocks (exit 0). `left < right`, `right' = 3 - left'` and `3 - left`/`3 - right` each get "goal not met: expected pass, got violation CanSwap" in `TeaCups.four.cfg`, and `left > right` gets deadlock and `CanSwap`; all exit 1. Starters: `TeaCups.cfg` still `violation NoneLost` and `Kettle.cfg` still `deadlock`. `TeaCups.four.cfg` is now `violation CanSwap` in the initial state (README updated), and `Kettle.pour.cfg` is still `violation CanPour`. New solution models `KettleHeatingPour` (property `PourOneCup`), `TeaCupsGuarded`, and `TeaCupsByThree.four`/`TeaCupsGuarded.four` (violation `CanSwap`) all meet their `@expect`. Solution folders: 7 of 7 and 8 of 8. `sh scripts/ci/specs-shard.sh 02`: 119 of 119 checks passed, "facts are fresh". `./tla facts --only 02`: 88 cfgs. `./tla gen`: 37 files up to date. `./tla check` on 02-01 (5/5), 02-02 (7/7), 02-03 (5/5), 02-04 (15/15), 02-review and 02-ai1 (8/8): all exit 0. `prose-lint`, `gap-check`, `spdx-check` and `pii-scan`: 0 errors, 0 warnings. `node site/build.mjs` to a scratch folder: 0 errors, no chapter 02 warnings. `./tla labs --check`: fresh. Not re-proved: the EXPLAIN 02-ex2 clauses "empties the kettle in one go" and "heats the water as it pours" have no committed model. The first was run as a wrong answer above. Scratch work was under `.tla-out/scratch/ch02r2/` and has been deleted.

### Chapter 08 · Messages in a world that loses them, remediation round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: the integrity round's edits re-verified by running them. Before this round's changes: `./tla check chapters/08-messages` 42 of 42; `./tla check 08-01` 6/6, `08-02` 6/6, `08-03` 9/9, `08-04` 4/4, `08-05` 5/5, `08-review` 3/3, `08-ai1` 2/2, `08-ai2` 3/3, `08-mx` 3/3; both gate references "gate passed" (7 steps, 5/5 hand and 2/2 killable systematic mutants) on a scratch root holding only chapter 08; the integrity round's read-only claims hold (04-ex1 starter trace is 6 states ending in two `GetAck` steps with message 2 never sent; `FairSpec` is `WF_vars(Send) /\ WF_vars(Deliver)`; the solution `OrderTracking` with `CONSTRAINT OneEventInFlight` keeps 7 of 15 distinct states). Deferred graders implemented (DECISIONS, "Chapter 08 remediation round", items 1 to 8); each was run on a scratch root with the reference and wrong answers, and each wrong answer was shown to pass the old checks first: 08-review `StaleInFlight` (oldest-first `Process` and a replacing `Emit`: "goal not met", witness not reached; best-follows-display: flaw still there) and `MCWrongFixes.oldest.cfg`; 08-mx `MCScoreFeed.any.cfg` (min-or-max and newest-or-second phones met all three old goals, now "got violation AnyUpdateCanArrive"); 01-ex2 `AppliesNewer` and witness `OlderApplied` (final-version-only and apply-only-`sent` replicas passed the old grader, now "got property AppliesNewer"; jump-to-`sent` fails `AppliedHasArrived`); 08-ai1 `MCMailPrefs.three.cfg` (LIFO link and `subscribed' = TRUE`: "goal not met … got pass"); 08-ai2 `MCEventFeed.transport.cfg` (`chan' = Tail(chan)` and `chan' = << >>` met the old reorder goal, now "got property EveryTakeConsumed"); 08-03-ex3 `MCLossyFifoChannel.cfg` (front-only `Lose`: witness `LostBehind` not reached; `Duplicate` or `Send` without the room guard: "got violation WithinCap"; both passed `LossyFifo.cfg`); 08-02-ex1 `OnlySent` (`msgs' = 1..N` and `msgs' = msgs \cup {(d % N) + 1}` met the old goal, now "got violation OnlySent"); gate 08 `DisplayedMeansAcked` and twin `CountedMeansConfirmed` (a first delivery that sends no ack, and one that acks earlier deliveries but not itself, each "gate passed" on the old hidden checks, now step 3 FAIL with "revisit 08-04"); `MCConfigPush.lossy.cfg` backs 08-02's lossy-replica sentence (trace Push, Push, Apply 1, Lose 2). After: `./tla check chapters/08-messages` 46/46, `./tla check solutions/chapters/08-messages` 45/45 (folder mode now skips `Hidden.cfg`), lesson ids as before plus `08-03` 10/10, `08-ai1` 3/3, `08-ai2` 4/4, `08-mx` 4/4; skeleton gates exit 1; `./tla --root <scratch> check --all` 143 of 143, including both gate references, every `@goal` = solution `@expect`, and the overlay rule
- [x] framing: README, ANSWER, EXPLAIN and HINTS text updated for each new check; 08-review hint 1 says "the teammate's two cfgs"; the 08-ai1 answer says why LIFO is rejected; 08-02 REASON trimmed from 1026 words (site lint warning) by cutting a topic sentence, a forward reference, the roofer analogy and a stock phrase
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; no new commit blocks
- [x] privacy: no absolute paths, personal names or emails added
- [x] numbers: no `{{fact}}` added; `./tla facts --only 08` (91 cfgs) then `./tla facts --check --only 08` fresh; `./tla gen` and `./tla gen --check` fresh (37 files); `prose-lint`, `ai-fixture-lint`, `pii-scan`, `spdx-check`, `gap-check` report nothing in chapter 08; `node site/build.mjs` to a scratch folder: 0 errors, no chapter 08 warnings
Notes: closes the integrity round's deferred list and its two unticked boxes. Still open: the integrity round's declined items (as recorded there); DECISIONS "Chapter 08 integrity round: open questions" 1 to 3 (`WHAT.md` voice, HINTS preamble, correct-choice position); engine: a TLC exception's detail line appears only in the raw log; NOTES.md has no 08-review/08-ai1/08-ai2 headings. No README carried a disclosure of the gaps closed here, so none was removed. Scratch work was under `.tla-out/scratch/ch08/` and has been deleted.
Verifier round (2026-11-29): nine holes reported, all nine reproduced on a scratch root before any change, all fixed or disclosed (DECISIONS, "Chapter 08 verifier round", items 1 to 8). Each check was run with `./tla --root <scratch> check …`. The verdicts:
- [x] gate 08: reference "gate passed" (16 distinct states, 5/5 hand and 2/2 killable systematic mutants). `Deliver` without `n \in net`, or with `n \in unacked` in its place: "hidden property DisplayedWasSent is violated" (both passed before, with 36 distinct states). Init `net = Notes`: "hidden property StartsEmpty is violated" (passed before, 9 states). `TypeOK == TRUE`: "error: The invariant of TypeOKCoversEveryVariable is equal to FALSE" (passed before). `TypeOK` without its `shown` line, or with `[Notes -> Int]`: "hidden property TypeOKCoversEveryVariable is violated". A right `TypeOK` in other forms (`SUBSET`, `\A x \in net : x \in Notes`, `shown[n] \in 0..1`): "gate passed". Twin: reference "gate passed" (16 states). `Store` without `r \in uplink`, or with `r \in outbox` in its place: "CountedWasTransmitted is violated". `uplink = Readings`: "StartsEmpty is violated". `TypeOK == TRUE`: the same error as the gate. Both skeletons: exit 1, with no mutant or hidden-property names printed. The reference `Safety` holds on the guard-less specs (no violation, 36 distinct states), so that bug cannot be a hand mutant (DECISIONS item 2).
- [x] 08-03-ex2 `MCConfigPushQueueGrader.cfg`: the starter meets `property TakesFront` (trace of 4 states). Reference: pass in 10 distinct states, both witnesses. The replica fix with `i \in 1..Len(chan)` still passes `ConfigPushQueue.cfg` but gets "goal not met: expected pass, got property TakesFront". `i = Len(chan)` also fails `TakesFront`, and a `chan[i] > current` guard fails it as well as deadlocking.
- [x] 08-02-ex2 `MCDepositLinkGrader.cfg`: the starter meets `violation NoDoubleCredit`. Reference: pass in 15 distinct states, `AllCredited` reached. `credits[d] = 0 /\ d = sent` and `credits[d] = 0 /\ \A e \in msgs : e <= d` both pass `DepositLink.cfg`, and both get "got violation CanCreditNew" (trace of 3 states).
- [x] 08-03-ex3 `GotInOrder` and `MCLossyFifoChannel.cap3.cfg`: reference passes both course cfgs (109 and 125 distinct states, `LostBehind` reached). A `Duplicate` that appends its copy to the back: Cap 2 still passes, Cap 3 gives "got violation GotInOrder" (trace Send, Send, Duplicate, three Receives, record 1, 2, 1). A take-any `Receive` with a learner cfg of only `TypeOK`: "got violation GotInOrder" in both. Starter: 5 of 5 at `error Init is false`.
- [x] 08-mx `ShowsArrived`: the starter still meets `violation AnyUpdateCanArrive`. Reference: 4 of 4, `MCScoreFeed.any.cfg` passes in 21 distinct states. `\E u \in 1..Updates` and `\E u \in 1..sent`: "got property ShowsArrived" (traces of 3 and 7 states), with the other three goals still met.
- [x] 08-ai2 `AnyEventCanArrive`: the starter's transport cfg now meets `violation AnyEventCanArrive` (trace Send, Send). Reference: 4 of 4, transport passes in 63 distinct states. LIFO (`i = Len(chan)`) met all four goals before and now gets "got violation AnyEventCanArrive". `chan' = Tail(chan)` is still rejected by the transport cfg.
- [x] 08-04-ex1 and 08-04-ex2: `sbit' = rbit`, and a sender that reads `delivered`, reach the same states as the reference (93 and 10 distinct states, "goal met: pass"). Disclosed in both READMEs, not graded.
- [x] whole unit: `./tla check chapters/08-messages` 49 of 49. `./tla check solutions/chapters/08-messages` 48 of 48. `./tla check 08-01` to `08-05`, `08-review`, `08-ai1`, `08-ai2` and `08-mx` all exit 0 (6, 7, 12, 4, 5, 3, 3, 4 and 4 checks). `./tla --root <chapter-08-only scratch> check --all` 152 of 152, with the overlay rule and both gate references. `./tla facts --only 08` (97 cfgs), then `facts --check --only 08` fresh. `./tla gen` and `gen --check` fresh (37 files). `gap-check`, `pii-scan` and `spdx-check` give 0 errors; `prose-lint` and `ai-fixture-lint` report nothing in chapter 08. `node site/build.mjs --out <scratch>`: 0 errors, no chapter 08 warnings. `node --test site/test/*.test.mjs`: 72 pass. READMEs, EXPLAINs, the 08-ai2 ANSWER and both gate READMEs describe the new checks. No absolute paths or names were added. Scratch work was under `.tla-out/scratch/ch08v/` and has been deleted.

### CP1 · Checkpoint after chapter 04, remediation round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: the integrity round's edits re-verified by running them. `./tla check checkpoints/CP1-after-04` 11 of 11 before this round's cfgs and 19 of 19 after; `./tla check solutions/checkpoints/CP1-after-04` 28 of 30 before (the misses were folder mode parsing the two `Hidden.tla` files, module `GateHidden`) and 38 of 38 after (the engine now leaves `Hidden.cfg` to the grader); `./tla check --checkpoint 1` and `--twin` on the skeletons exit 1; on a scratch root with both references laid over the skeletons, both print "gate passed" (9 and 14 distinct states, every hidden witness, 6/6 hand and 4/4 killable systematic mutants) and every cfg in both learner folders prints "goal met" (8 of 8 each)
- [x] semantics (new graders): `OneAtATime` in both domains. New shortcut cfgs `return`/`giveback`, `double`, `shed`/`desk` (each `@goal: property OneAtATime`) and the positive control `handout`/`loan` (`@goal: pass`, `@coverage: all`, "all 5 actions fired"); each violation trace ends in its shortcut (`PairReturn`, `DoubleDock`, `TwoFromShed`, `PairGiveBack`, `DoubleStore`, `TwoFromDesk`). The grader runs them in step 2. Wrong answers on the scratch root, each "gate not passed": `[][Next]_vars` fails `handout` (`loan`) with "property OneAtATime"; a docked-only (stored-only) bound fails `return` and `shed` (`giveback` and `desk`) with "pass", where before this round it met all four cfgs; bounds on docked+shed, riding+shed, docked+riding, riding alone and shed alone each fail at least one new or old cfg, in both domains; `[][docked' # docked]_vars` fails `handout`; a `Safety` with `= 3` typed in fails three shortcut cfgs with "violation Safety". The references pass all six in each domain
- [x] semantics (classify): the deferred item 2 cfgs exist. `ClassifyTransfers.cfg` "expected outcome met: deadlock" (trace FinishFirst, FinishSecond); `ClassifyTransfers.nodeadlock.cfg` pass, "all 2 actions fired", witness `BothDone` reached
- [x] framing: both spec READMEs say the grader runs the shortcut cfgs, that `handout`/`loan` must hold because "one at a time" is about how many, not which routes, and that `BikeDockProps.cfg`/`LaptopLockersProps.cfg` are folder-only; "four cfgs" is now eight; the reference comments say why `[][Next]_vars` is no answer; the CP1 README and `PROBE-ANSWERS.md` no longer claim the progress page shows delayed-transfer accuracy (nothing records probe answers); "chapter 09 introduces" in probe 1 checked (chapter 09 is `09-eventually`); "a perfectly good state" trimmed
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; the README bullet lists are plain markdown
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors, 0 warnings
- [x] numbers: no hand-typed TLC counts added; `./tla facts --only checkpoints/CP1` and `--only solutions/checkpoints/CP1`, then `facts --check --only checkpoints/CP1,solutions/checkpoints/CP1` "facts are fresh"; `./tla gen` then `gen --check` fresh (37 files); `prose-lint` reports nothing for CP1 (its one error is chapter 03's); `gap-check`, `spdx-check` 0 errors, 0 warnings; `ai-fixture-lint` 0 errors, no CP1 warning; `node site/build.mjs` to a scratch folder 0 errors, no CP1 warning. The requirement sections are unchanged (under 300 words)
Notes: DECISIONS, "Checkpoint CP1 remediation round", items 1 to 5 and one open question. The integrity round's unticked boxes now pass, and its deferred `OneAtATime` and classify item 2 checks exist. Still open: a fused two-move step with the same net effect as one move stays invisible to a count model (stated in the reference); AUTHORING §5.3's delayed-transfer page (CP2 open question 4). Scratch work was under `.tla-out/scratch/cp1/` and has been deleted.
Verifier round (2026-11-29), appended: two findings on this round, both real, both fixed (DECISIONS, "Checkpoint CP1 verifier round").
- [x] semantics (finding 1, MAJOR, new graders `MCShortcuts.crowd`/`recall`/`report` and twin `crowd`/`recall`/`handin`): reproduced first. On a scratch root with the reference laid over the skeleton, W1 (six one-sided bounds without `shed' <= shed + 1`) printed "gate passed", exit 0, all six old shortcut cfgs "goal met". With the new cfgs taken out of a scratch root, W10 (without `docked <= docked' + 1`) and twin T1 (without `atDesk' <= atDesk + 1`) each still print "gate passed", exit 0. After the fix, `./tla check checkpoints/CP1-after-04/spec` and `…/spec/twin` 11 of 11 each; `./tla check solutions/checkpoints/CP1-after-04` 44 of 44. Each new solution cfg is "action property OneAtATime violated" with the trace ending in its shortcut (`CrowdRent` riders 0 -> 2; `RecallAndRent` docked 3 -> 1; `Rent` then `RecallAndReport` shed 1 -> 3; twin `CrowdBorrow`, `RecallAndBorrow`, `Borrow` then `RecallAndHandIn`). On scratch roots with the references laid over the skeletons, `--checkpoint 1` and `--twin` both print "gate passed", exit 0 (9 and 14 distinct states, every hidden witness, 6/6 hand and 4/4 killable systematic mutants, all nine shortcut cfgs "goal met"). Wrong answers, each "gate not passed", exit 1, in both domains: dropping each one of the six bounds alone fails exactly the cfg for its step (bike: rise of dock `double`, fall of dock `recall`, rise of riders `crowd`, fall of riders `return`, rise of shed `report`, fall of shed `shed`; twin: `double`, `recall`, `crowd`, `giveback`, `handin`, `desk`); the verifier's W2/T2 fail `crowd` and `report` (`handin`); decreases-only fails `crowd`, `double`, `report` (`handin`); increases-only fails `recall`, `return`, `shed` (`giveback`, `desk`); conservation-only fails all eight two-unit cfgs; "some count unchanged" fails `trolley`, `group` (`cart`, `pair`); `[][Next]_vars` fails `handout` (`loan`) with property `OneAtATime`. Skeleton gates still exit 1
- [x] framing (finding 2, MINOR): the four `*Props.tla` headers no longer say "the two MCShortcuts cfgs … moves the operator ruled out"; they say nine cfgs, eight two-unit moves to reject, one one-unit move (`handout`/`loan`) to accept. Both spec READMEs say nine shortcut cfgs and eleven folder cfgs, and list the eight two-unit cfgs. Both `MCShortcuts.tla` headers say nine moves, and that some two-unit moves also take routes the requirement lacks. DECISIONS remediation item 1 and its open question corrected by the new section (append-only)
- [x] numbers: `./tla facts --only checkpoints/CP1` (69 cfgs) and `--only solutions/checkpoints/CP1` (44 cfgs), then `facts --check --only checkpoints/CP1,solutions/checkpoints/CP1` "facts are fresh"; `./tla gen` 37 files up to date, `gen --check` fresh; `gap-check`, `spdx-check`, `pii-scan`, `prose-lint` 0 errors, 0 warnings; `ai-fixture-lint` 0 errors, no CP1 warning; `node site/build.mjs` to a scratch folder 0 errors, no CP1 warning. No absolute paths or personal names added. Scratch work was under `.tla-out/scratch/cp1v/` and has been deleted.

### Site · Labs keyboard round ("/" and arrow keys, AUTHORING §9.6) · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: `node site/build.mjs` 0 errors (8 warnings, all prose word counts outside this scope); `node --test site/test/*.test.mjs` 72 of 72; `html-scan` 0 errors, 0 warnings; `headers-check` 0 errors, 0 warnings; `spdx-check` and `pii-scan` 0 errors
- [x] semantics (new check): `site/test/lab-keys.test.mjs`, 6 tests, run against the built site in headless Chrome. The reference passes 6 of 6. Ten wrong implementations, each built and run on its own, each fail it: no "/" handler in the scheduler; "/" taken inside text fields; `rove` landing on hidden steps; filmstrip Enter not going to a match; count Find announcing the total; the lasso re-rendering its toggles on rename; no arrows over filmstrip choices; induct rows not roving; and each of the two missing `[hidden]` guards
- [x] framing: every new control has a visible label; keys are named in group labels, `aria-keyshortcuts` and the opening announcement
- [x] originality: all code written for this course
- [x] accessibility: keyboard paths checked in the browser in all four labs (count, fold, induct and grow for the state space); every Find result is announced in the lab's `aria-live` line; matches are marked with a word as well as a border; no horizontal page scroll at 390 px; touch targets reuse the 2.75rem controls
- [x] privacy: no absolute paths, personal names or emails added; the test keeps its Chrome profile under the gitignored `.tla-out/` and removes it
- [x] numbers: none added
Notes: DECISIONS, "Labs keyboard round", items 1 to 7. Closes the integration round's open question 4. Budgets after the change: lab runtime 6.7 KB gz of 30 KB; scheduler.js 11.1 KB, state-space.js 9.4 KB, lasso.js 8.9 KB, filmstrip.js 7.1 KB gz. Not run: axe-core (its CI-only package is not installed here, and this round does no npm installs). Left open: 09-01's exercise placement (not a site matter).

### Chapter 03 · Meet TLC, remediation round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: the integrity round's edits re-run. `sh scripts/ci/specs-shard.sh 03` (check --all semantics) "128 of 128 checks passed" (104 before this round; the 24 new checks are 8 course-grader cfgs, their 8 solution cfgs and 8 `@goal`/`@expect` pairings; the gate references now include the new hidden checks); `./tla check 03-01` to `03-05` met every expected outcome (7, 7, 5, 7, 14), `03-review` 2 of 2, `03-ai1` 3 of 3, `03-ai2` met; `./tla check --gate 03` and `--twin` on the skeletons exit 1 at step 2 with no mutant text, and with the references laid over on a scratch root, "gate passed" (5/5 hand, 1/1 killable systematic mutants). Prose claims from that round checked by runs: an unchanged step counts as fired (a no-op pour prints "coverage: all 6 actions fired"); `TLCGet("level")` is 0 while `Init` is evaluated; a skeleton with `FALSE` actions deadlocks in its initial state; 03-03-ex2's broken pours fire every action; other jug sizes (2/5 for 01-ex1, 2/4 for 04-ex1) pass; the 4/6 kitchen reaches fewer states than the `EmptyOrFull` bound; `PrintT` output and the `Assert` message are only in the raw log. One claim was wrong and is fixed: 03-05 said `./tla` shows neither aid's text, but the `expected outcome met` line echoes the cfg's `@expect` regex; it now says the summary shows only a one-line verdict
- [x] semantics (deferred graders, each run against the reference, which passes, and wrong answers, which fail): 03-01-ex2 `MCKitchenMeasures` (mirror of `PourSmallIntoBig`): a no-op pour and an all-or-nothing pour fail `PourWheneverMirror`, a pour that may also drain the big jug fails `PourMatchesMirror`. 03-02-ex1 `MCKitchenMeasures` (every pair): `big # 6` and `small + big # 4` fail `ClaimIsAboutFour`; `~(big = 4)` passes. 03-03-ex1 `MCKitchenMeasures` (mirror of `FillSmall`): guards `big = 0` and `small < Small` fail `FillWheneverMirror`; `big # Big` passes. 03-04-ex2 `MCKitchenMeasures`: a small-jug spill, a two-cup spill and a `big > 1` guard fail `SpillWheneverBigHasWater`; a spill that may also take a cup from the small jug fails `SpillTakesOneFromBig`. 03-05-ex1 `MCThermostat` (every pairing): a `TypeOK` with no `temp` conjunct, `TypeOK == FALSE` and a band-limited `temp` fail `TypeOKAsStated`; `temp >= 0` passes. 03-05-ex3 `MCMicrowave` and `MCMicrowave.interlock`: an `OpenDoor` that keeps heating with `DoorInterlock` left out of the cfg, and a `Start` with no door guard, fail `NeverHeatsOpen`; a `Tick` that never switches off fails `HeatsOnlyWithTime`; a correct oven with `DoorInterlock == TRUE` fails `InterlockAsStated`; a door-first `DoorInterlock` passes. 03-ai1 `MCLiftDoor.states`: a floor-1-only `DoorSafe` (which passed every earlier check) and `~moving` fail `ClaimIsDoorSafe`; a door-first `DoorSafe` passes. Gate and twin `Hidden`: a `Dispense`/`PrintTicket` that keeps the credit and a one-coin refund/cancel fail `CoinSteps` (revisit 02-01); a hard-coded price/fee fails `SafetyFollowsPrice`/`SafetyFollowsFee` (revisit 03-01); `box = sales * Price` and `box \div Price >= sales` pass; `Safety == TRUE` passes step 3 and fails step 6 (0/5 hand mutants). No hidden log carries a TLC warning
- [x] framing: README disclosures of the closed gaps replaced by what each course check does (01-ex2, 02-ex1, 03-ex1, 04-ex2, 05-ex1, 05-ex3, ai1, both gate READMEs, whose "does not check three things" lists are gone); READMEs say which block to read first where a check now runs several cfgs; 03-05-ex1 step 1 runs the teammate's cfg alone before `./tla trace --full` (DECISIONS item 4); 03-03's "only coverage notices" scoped to the cfg's checks; EXPLAINs of 01-ex2, 03-ex1 and 05-ex3 and the ai1 ANSWER and hint 3 name the new checks; 05-ex3's EXPLAIN "most survivors" replaced by what `./tla mutate` on the reference shows (every survivor misses the interlock, some break another oven line); 02-ex1's module comment names `KitchenMeasures.grader.cfg`
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; lesson 02 back inside its prose budget (the integrity round's cuts had left it at 1196 words)
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: no hand-typed count added; `./tla facts --only 03`, then `facts --check --only 03` "facts are fresh"; `./tla gen` and `gen --check` fresh (37 files); `prose-lint` 0 errors, 0 warnings (the path in 05-ex1 step 1 carries a lint-allow); `ai-fixture-lint` 0 errors, no chapter 03 warning; `gap-check`, `spdx-check` 0 errors; `node site/build.mjs` 0 errors, no chapter 03 warning
Notes: DECISIONS, "Chapter 03 remediation round", items 1 to 5. Every grader the integrity round deferred now exists and is run. Still open (DECISIONS open questions): `./tla trace` after a multi-cfg check replays the last run to finish (engine); 03-05-ex2 g1 marker deletion; 03-05-ex3 action-level lines (disclosed in its README); the MacTutor citation, not checkable offline. Declined from the integrity round, unchanged: the `IceMaker` `BinSize` comment (teammate fixture). Scratch work was under `.tla-out/scratch/ch03/` and has been deleted.

Verifier round (same day, same scope): the seven findings were each reproduced on a scratch copy before any change. All are real and all are fixed (DECISIONS, "Chapter 03 verifier round", items 1 to 7). Gate runs used `./tla --root <scratch> check --gate 03 [--twin]`, with the references laid over the gate folder. Reproductions, before the fix: a `Refund` guarded by `credit = Price` and a `Cancel` guarded by `paid = Fee` each got "gate passed". `Safety == sales > 0 => box >= Price`, and the twin's version, each got "gate passed" (5/5 hand mutants). A coin action guarded by `credit < Price /\ (stock > 0 \/ credit = 0)` also got "gate passed": the same gap, which the verifier did not name. After: both references "gate passed", step 3 "every hidden property holds (9 distinct states)", step 6 "kill 6/6 hand mutants and 1/1 killable systematic mutants", and no TLC warning in the hidden log. Each of these now gets "gate not passed", exit 1: refund `credit = Price` (step 3, `RefundWheneverCredit`, "revisit 02-03"); refund `credit > 0 /\ (credit = Price \/ stock = 0)` (`RefundWheneverCredit`); the second-coin guard (`InsertWhileRoom`); twin cancel `paid = Fee` (`CancelWheneverPaid`); twin feed `paid < Fee /\ (paper > 0 \/ paid = 0)` (`FeedWhileRoom`); first-sale-only `Safety` on both sides (step 6, 5/6, "Mutant 6 … Your properties didn't notice", "revisit 03-02"); `box >= sales` (3/6: M1, M5, M6). Still passing, as they should: refund `credit >= 0` (adds only a stuttering step) and `Safety == box = sales * Price`. The skeleton gates exit 1 with no mutant text; step 3 now names `InsertWhileRoom` (`FeedWhileRoom`), where it used to report a deadlock.

03-05-ex3, before the fix: `TypeOK == TRUE` and a cfg with no `INVARIANT` lines each got 3 of 3 met. After: 4 cfgs, with the reference 4 of 4 met (exit 0). Each of these fails one cfg (exit 1): `TypeOK == TRUE`, a `TypeOK` without `heating`, `timer \in Nat` and `timer <= MaxTime` ("got violation TypeOKAsStated" in `MCMicrowaveType.cfg`; its witnesses `DoorAjar`, `NotHeatingValue` and `TimerPastMax` are reached on the solution); `heating' = (timer' > 1)` ("got violation TickCountsDown"); `Init` with `timer \in 0..MaxTime` and with `door \in {"open", "closed"}` ("got violation StartsIdle"). These pass: a `TypeOK` written with `=` and `\/`, and `heating' = (timer > 1)`. The cfg with no `INVARIANT` lines still gets 4 of 4. No course cfg can see it, and the README now says so. 03-05-ex1, before: `heater # "of"` got 2 of 2. After: it gets "got violation TypeOKAsStated" (1 of 2), and so do `heater \in STRING` and a `TypeOK` without `temp`. The reference and `(heater = "on" \/ heater = "off")` get 2 of 2. 03-01-ex2, before: a pour with 3 typed for `Small` got 2 of 2. After, 3 cfgs: it fails `MCKitchenMeasures.other.cfg` with `PourWheneverMirror`, and a no-op pour fails both mirror cfgs. 03-03-ex1, before: guard `big < 7` got 2 of 2. After: it fails `.other.cfg` with `FillWheneverMirror`, and `big = 0` fails both. Both references get 3 of 3. Lesson 03-05's sentence on the `Assert` summary was rewritten against the output of `./tla check chapters/03-meet-tlc/specs/MCThermostat.assert.cfg` and its raw log.

Runs after all edits: `./tla facts --only 03` (86 cfgs); `sh scripts/ci/specs-shard.sh 03`: "137 of 137 checks passed", including "03-gate reference passes every gate step" and the same for the twin, then "facts are fresh". The 9 new checks are 3 new course cfgs, their 3 solution cfgs and 3 `@goal`/`@expect` pairs. `./tla check` on `03-01` 8/8, `03-02` 7/7, `03-03` 6/6, `03-04` 7/7, `03-05` 15/15, `03-review` 2/2, `03-ai1` 3/3; `03-ai2` met. `./tla gen`: 37 files up to date, and `gen --check` fresh. `prose-lint`, `gap-check`, `spdx-check`, `pii-scan` and `headers-check` 0 errors. `ai-fixture-lint` and `front-matter` give 0 errors and no chapter 03 warning. `node site/build.mjs --out <scratch>` gives 0 errors and no chapter 03 warning. Scratch work was under `.tla-out/scratch/ch03-r2/` and has been deleted.

### Chapter 05 · Just enough set theory, remediation round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: each of the 57 integrity findings (`.tla-out/integrity/ch05-findings.json`, 1 BLOCKER, 17 MAJOR) re-checked, and each grader finding first reproduced on a scratch folder (`./tla check <scratch>`: starter folder, solution `.tla` overlaid, one edit). The BLOCKER and its duplicates are true (a misspelt name in a cfg is a fresh model value) and the 05-05 sentence is rewritten; the constant-level-invariant claim is false as written (TLC evaluated `Free \in Guests` as an INVARIANT with `Init == FALSE` and stopped with "The invariant of CFalse is equal to FALSE" before any initial state), so the fold and card 05-05-b now name the real difference. New checks (DECISIONS, "Chapter 05 remediation round", item 1), each run with the reference ("goal met") and wrong answers ("goal not met"): 01-ex1 `Taken == bookings` and the guests filter fail `TakenAreSeats`, `Taken == Seats` fails `CountsAgree`; 01-ex2 "no guest holds every seat", `Cardinality(bookings) <= Cardinality(Guests)` and `NoDoubleBooking` each "got pass" on the new `MCGuardedSeatBooking.cfg` (the first met both old goals); 02-ex2 a `Book` without the free-seat guard and one guarded `seat[sh, s] # g` each "got property NoResale" (the first met every old goal), `TypeOK == TRUE` and a range-only `TypeOK` each "got pass" on `MCSeatChart.cfg`; 03-ex2 the receiver-already-reads guard (1817 states, met the old goal) "witness FirstShareBoth NOT reached", read-with-write fails `WriteTopUp`, no-write fails three witnesses; 03-ex3 a `Board` that cannot fire on a full queue (met the old goal) and one that cannot fire on a queue of one each "got violation StopsOnlyWhenDone", a neighbours-only `NoDuplicates` "got pass" on `MCBoardingQueue.cfg`; 04-ex2 refuse-whole-offer (met all three old goals), no room guard and `last' = fits` each "got violation NeverAllBack", an all-or-nothing `Deliver` that is not enabled when the offer does not fit misses the carryback goal; 05-ex1 `ASSUME Free # CHOOSE g \in Guests : TRUE` (met both old goals) "got violation AtMostOneSeat" on `SeatChart.lastguest.cfg`, `ASSUME Free \notin Seats` fails two cfgs; 05-ex2 `[Bins -> Nat]` and `\A b : qty[b] >= 0` "got pass" on the overfull cfg, an upper bound alone "got pass" on the underflow cfg (all three met both old goals); 05-review the outer-quantifier swap (met all three old goals) is "the flaw is still there" on `MCQuorumCommit.four.cfg`, waiting for every replica misses `EarlyCommit`; 05-ai1 `enabled # Conflicting` (met all three old goals) "got pass" on `MCFeatureFlags.third.cfg`, `Cardinality(enabled) <= 2` and `enabled # Flags` fail the pair cfg; gate and twin, with the references laid over the skeletons and restored afterwards: both "gate passed" (6/6 hand, 6/6 killable systematic mutants), a correct `Cancel` guarded by `<<r, t>> \in held[p]` passes, and two cancel-for-someone-else variants per domain that keep both calendars in step each fail step 3 with "hidden property OwnerCancels" ("OwnerReturns") and "revisit 05-02". After: `./tla check` 05-01 6/6, 05-02 6/6, 05-03 7/7, 05-04 8/8, 05-05 11/11, 05-review 4/4, 05-ai1 4/4, 05-mx 2/2, every starter at its `@expect`; `./tla check solutions/chapters/05-just-enough-set-theory` 37 of 37 (folder mode now skips `Hidden.cfg`, so finding 55 is closed by the engine); skeleton gates exit 1 with no mutant text; `scripts/ci/specs-shard.sh 05` (check --all semantics, gate references and hand mutants) 148 of 148
- [x] framing: false or loose claims corrected: the BoardingQueue cfg comment and EXPLAIN (coverage and a witness do not rule out an early stop), the KeyCabinet comment and README (coverage counts stuttering steps), the 05-01 HINTS and EXPLAIN model answers ("not weaker in this model"), the gate Props comments (Safety is not run on the learner's spec), the gate READMEs (the "does not check who cancels" disclosures go, the new hidden property is named), the 05-04-ex2 EXPLAIN and carryback comment, REVIEW.md step 2 and the review comment (two different sizes), `MCSeatChart` ("most" initial states) and `ReusedLetName` headers, CONCEPTS (untyped model values, `\A` over `Levels = {}`, element-by-element evaluation, RECURSIVE cited to the TLA+ Version 2 guide, Specifying Systems sections 5.5, 6.3 and 6.6 checked against the book's table of contents), the 05-05 witness sentence, 05-02's band and REASON for 27, 05-01 b's `other` band, 05-01's RECALL bridge; slop cut: "the most common slip", "Most modelling mistakes in this chapter", "None of it is there for its own sake", "it pays to look for each", a restated aphorism in 05-02, the `And` run in 05-02's editor tips (now a list), the REVIEW-ANSWER repetition; hints 3 for 05-02-ex2, 05-03-ex1 and 05-05-ex1 no longer dictate the formula; 05-03-ex1 and 05-02-ex2 point at the raw log; 05-03-ex3 says why whole-action mutants survive (`./tla mutate` on the reference: M3 and M5, the two dropped `Next` disjuncts, survive; 4 of 6 killed); 05-ai1 names where its NOTES go; the chapter README says lessons are read rendered and calls 05-ai1 curated
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; every commit keeps feedback for each choice
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors, 0 warnings
- [x] numbers: no hand-typed counts added; `./tla facts --only 05` (92 cfgs), `facts --check --only 05` fresh; `./tla gen` rewrote chapter 05's `PREDICT-ANSWERS.md` (05-01 b and 05-02 a bands), `gen --check` fresh (37 files); `./tla labs --check` ok for `SeatChart`; `prose-lint` nothing in chapter 05 (its one error is chapter 03's); `ai-fixture-lint` 0 errors, no chapter 05 warning; `gap-check`, `spdx-check`, `front-matter` 0 errors; `node site/build.mjs` to a scratch folder 0 errors, no chapter 05 warning, so lesson, REASON and README budgets hold (the 05-03-ex3 README trimmed to 499 words)
Notes: declined with evidence: finding 22 (already fixed: lesson 05-03 cites section 5.4 and chapter 18, both checked), 31 and 44 (fixed by the supervisor; regenerated), 55 (engine, now fixed), the warm-up redesign of 15, the CONCEPTS cut of 36, and the head-only half of 10 (DECISIONS items 2 to 4). Still open: DECISIONS "Open questions (chapter 05 remediation round)" 1 (engine coverage counts stuttering steps) and 2 ("AI-written" in other chapters' READMEs). `specs-shard.sh` writes its scratch root under `/tmp` by design; it was removed after the run. Scratch work was under `.tla-out/scratch/ch05/` and has been deleted.
Verifier round (2026-11-29), appended: eight findings checked; seven real and fixed, and one a correction to the round's report (DECISIONS, "Chapter 05 owner: verifier round", items 6 to 12). Every grader hole was reproduced before the change on a scratch copy (starter folder, solution `.tla` overlaid, `@goal` used as `@expect`, one edit; gates on a scratch root with the references laid over the skeletons). (1) Gates: with a one-way agreement clause (`held`=>`cal`, twin `loans`=>`shelf`) both gates printed "kill 6/6 hand mutants and 6/6 killable systematic mutants", "gate passed". New `M7` per side. After: the reference "kill 7/7 hand mutants and 6/6", "gate passed" (both sides); the one-way clause "kill 6/7", "Mutant 7: Book checks every rule through the room calendars …", "gate not passed", "revisit 05-02" (both sides); the one-way clause with the quota written over `cal` (`shelf`) also "kill 6/7"; the other half alone "kill 4/7"; an equivalent two-implication clause "gate passed". (2) 05-03-ex3: LIFO `Board`, prepend `Join` and board-everyone each met 4 of 4 before. After, with `BackInFrontOut` on `MCBoardingQueue.stuck.cfg`, each gets "got property BackInFrontOut" (3 of 4), and so does a `Board` that boards the back passenger but takes the `Tail`. The reference and an equivalent answer (`queue \o << p >>`, `SubSeq(queue, 2, Len(queue))`, `queue[1]`) meet 4 of 4. The three wrong gates and the reference each report the same distinct-state count in the raw log, which is the reason EXPLAIN gives. (3) 05-mx: the copy-`Take` `Return` met 2 of 2 on the old cfgs. After, with `ReturnHangsKey` on the grader, it gets "got violation ReturnHangsKey"; so do `UNCHANGED holder` and a `Return` that hangs every key back. A `holder[k] # Hook` guard still gets "got property HolderReturns" on both cfgs. The reference meets 2 of 2. The starter is still `pass`/`deadlock`. The false comment "Whether keys come back is for the deadlock check" is gone. (4) 05-04-ex2: `0..MaxDelivery` met 3 of 3 before. After, it gets "got property NoEmptyOffer". `back' = 0` and `1..MaxDelivery-1` miss the course goals, and `ledger' = ledger + n` gets "violation LedgerMatches". The reference meets 3 of 3, and the starter is still 3 of 3 `pass`. (5) Gate `TypeOK`: with the reference elsewhere, a domain-only `TypeOK` reached "gate passed" before. After, it gets "hidden property TypeOKRejectsStrayCal is violated" and "revisit 05-02"; the twin gets `…StrayShelf`. A correct `cal` with `DOMAIN held = People` gets "TypeOKRejectsSwapped is violated" and "revisit 05-03" (both sides). `TypeOK == TRUE` gets "error: The invariant of TypeOKRejectsStrayCal is equal to FALSE" (step 3 FAIL, no revisit line; the Hidden comment says so). The equivalent quantified form passes (both sides), and both references pass every step. (6) 05-02-ex2: `DOMAIN seat = Shows \X Seats` met 2 of 2 before. After, it gets "expected violation TypeOK, got pass" on `MCSeatChart.range.cfg`. Range-only and `TRUE` fail too, and the reference and a DOMAIN-plus-per-entry `TypeOK` meet 3 of 3. The starter is `violation TypeOK` on the new cfg. (7) 05-05-ex2: emptying `Ship` met the four old cfgs. After, it gets "got property OneUnitAtATime" on the new `MCStoreroom.step.cfg`, and so does a ship-two `Ship`. The reference meets 5 of 5. Starter: `error Evaluating action property OneUnitAtATime failed`, and the other four starter outcomes are unchanged. (8) True: the round's report said no checkpoint covers chapter 05, but `checkpoints/CP2-after-08/README.md` lists chapters 05 to 08. CP2's chapter-05 ties are transfer probe 1 (re-poses 05-02 a and b), Hidden `@lesson 05-02` and `M5` `lesson: 05-01`. This round changed no lesson id or prediction. `./tla check solutions/checkpoints/CP2-after-08/transfer` gives 2 of 2. CP2's owner should re-verify the rest. After: `./tla check` 05-01 6/6, 05-02 7/7, 05-03 7/7, 05-04 8/8, 05-05 12/12, 05-mx 2/2, 05-review 4/4, 05-ai1 4/4 (exit 0). `./tla check solutions/chapters/05-just-enough-set-theory` 39 of 39. Skeleton gates exit 1 with no mutant text. `./tla --root <fresh scratch root with chapter 05 and its solutions> check --all` 154 of 154, including both "reference passes every gate step" and the overlay rule for `KeyCabinet.tla` and `InventoryLedger.tla`. `./tla facts --only 05` 96 cfgs, `facts --check --only 05` fresh. `./tla gen` and `gen --check` fresh (37 files). `prose-lint`, `gap-check`, `spdx-check`, `pii-scan` 0 errors, 0 warnings. `ai-fixture-lint` 0 errors, no chapter 05 warning. `node site/build.mjs` to a scratch folder 0 errors, no chapter 05 warning (README budgets hold). Scratch work was under `.tla-out/scratch/ch05r2/` and has been deleted.

### Chapter 11 · Refinement is implication, remediation round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: re-verified the integrity round by running it. `./tla check chapters/11-refinement` (53 of 53 before this round's changes, 59 of 59 after) and `./tla check solutions/chapters/11-refinement` (38 of 38 after); every lesson and item id (`11-01` to `11-05`, `11-mx`, `11-ai1`, `11-ai2`, `11-review`) meets its expected outcome; `./tla --root <scratch> check --all` on a root holding only chapter 11: 154 of 154, including "11-gate reference passes every gate step" and the same for `11-gate-twin`; the starters print "gate not passed". The 11-04-ex1 `LockstepKV` split passes as starter and solution and the overlay rule holds. Each gate and twin hand mutant was run through `--gate 11`: M1, M3, M5 fail `CleanMatchesMemory` (`CleanJournalMatchesFile`), M2 and M4 fail `DirtyLineIsValid` (`CommittedJournalExists`), matching every `WHAT.md` lesson tag. The deferred graders are now committed and run; each was run on the reference (passes) and on wrong answers that the old graders accepted (now fail), on a scratch root: 01-ex1 early-ack model starts with both copies written ("the backup is not empty" and "some key agrees" now get `goal not met` on `MCReplicatedKV.early.cfg`; the former met all goals before); 01-ex2 `MCTwoCopyKV.shape.cfg` (`WriteShape`, `CopyShape`, `CrashShape`: a per-key copy, a crash that clears one key and a write that sets every key pass the two old cfgs and fail here); 02-ex2 `StartsFree` in `AtomicLock.cfg` (`Init == holder \in Clients \cup {None}` met both goals before; it and `Init == TypeOK` now fail); 03-ex1 `KeysA = {k1, k3}` (a one-value-per-shard `CHOOSE` mapping passed with one key per shard and now fails `KVStep`; a mapping that ignores shard B fails its witness); 03-ex2's answer no longer appears in the lesson: `MCLoggedRelay`'s `ChanGot` now reads `q` off the relay's log and the outbox, and `MCLoggedRelay.got.cfg` gives the same 7-state `GotStep` trace; 03-ex3 `MCQueue.cfg` runs the learner's `Queue` alone (`OneCopyOfEachTask`, `JoinsAtBack`, `FrontLeaves`: a `Dequeue` that takes any waiting task, an `Enqueue` without guards and one without the held guard all pass `MCTaskBoard.grader.cfg` and fail here); 05-ex1 `MCAlternatingBit.deaf.cfg` swaps in a receiver that never delivers (`RcvData <- DeafRcvData`; a `Fairness` with `<>(out = Input)` or `[]<>(~busy)` added passes the live cfg and now fails here); 05-ex2 `MCHistoryFlagClient.keep.cfg` (`PublishKept`, `PublishSame`, `StartsAsFlagClient`: a publish guarded by `server # v` or by `v \in everPublished => v # server` passes `HistoryFlagClient.cfg` and fails here) and the twist `MCHistoryFlagClient.fallback.cfg` (a built-in default; `RStep` fails for every history); mx `MCReceiptPrinter.other.cfg` (the other order unlucky: `copies[CHOOSE o \in Orders : TRUE] <= 1` met all three goals before and now fails; "some order" fails two); review `FailoverPromotes` in `MCReplicatedKV.cfg` (a `Failover` that only empties the backup met both goals before and now fails; the starter still stops at `KVStep`)
- [x] framing: READMEs no longer disclose the closed gaps (01-ex2 "compare your actions yourself", 02-ex2 "neither cfg pins down Init", 03-ex3 "check the strict side yourself", 05-ex1 "does not read the shape", 05-ex2 "confirm that no guard reads everPublished", REVIEW.md "passes both cfgs too"); the 01-ex1 README keeps that two models bracket the claim without pinning it down, and 05-ex1 says the sender's conjunct is not read; EXPLAINs for 01-ex1, 03-ex3 and 05-ex2 match the new graders
- [x] originality: all edits written for this course
- [x] accessibility: no structural change
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors, 0 warnings
- [x] numbers: no hand-typed counts; `./tla facts --only 11` (97 cfgs), `facts --check --only 11` fresh; `./tla gen` and `gen --check` fresh (37 files; PREDICT files already matched the integrity round's commits); `prose-lint` nothing in chapter 11 (its one error is in a capstone); `ai-fixture-lint`, `gap-check`, `spdx-check`, `front-matter` 0 errors and no chapter 11 warning; `node site/build.mjs` to a scratch folder: 0 errors and no chapter 11 warning (the 11-03 and 11-04 REASON sections were trimmed back under 1,000 words); the 05-ex2 step added no minutes, to keep the practice budget
Notes: still open, each in DECISIONS: AUTHORING §13.4 and gate 11; gate step 7 prints `property ?` on a refinement failure (reproduced on every hand mutant this round); the prose lint skips every fenced block, `commit` included. During this round `./tla check solutions/chapters/11-refinement` stopped listing the two `Hidden.cfg` files (32 of 34 at the start, with their staged-module parse errors; 38 of 38 at the end); the engine is outside this unit. Scratch work was under `.tla-out/scratch/ch11/` and has been deleted.
Verifier round (same day; DECISIONS, "Chapter 11 owner: verifier round", items 5 to 9 and open question 4). Six findings re-run; five fixed, one already open for the engine owner. Every wrong answer below was run on a scratch copy under `.tla-out/scratch/ch11v/` (since deleted), first against the old graders where the finding claimed a false pass.
- [x] semantics (gate): on a scratch learner root with the reference laid over, a `Fill` that keeps `valid` in its `UNCHANGED` list and a twin `Backup` that keeps `present` both printed "gate passed" (39 distinct states). With the new hidden `FillMakesValid` / `BackupCreates`, the references still pass all seven steps (36 distinct states, 5/5 hand and 1/1 killable systematic mutants, `Ref!Spec`). Those two answers, and a `Fill`/`Backup` also guarded by `mem # None`/`disk # None`, fail step 3 with "hidden property FillMakesValid is violated" (`BackupCreates`) and "revisit 02-02". Still passes, by design (DECISIONS item 5): `valid' = (mem # None)` and `present' = (disk # None)` (33 distinct states), whose only difference is a stutter where the reference makes a valid line holding `None`
- [x] semantics (01-ex2): new INVARIANT `ShapeEnabled` in `MCTwoCopyKV.shape.cfg` (starter and solution). Reference: 3 of 3 "goal met: pass" (49 distinct states). Copy only into an empty backup, Copy only once every key is written (25 states), a crash only when `backup = primary`, and a write-once `Write`: each "goal not met: expected pass, got violation ShapeEnabled". The starter's shape cfg now expects `violation ShapeEnabled`, and `./tla check 11-01-ex2` meets all three starter outcomes
- [x] semantics (03-ex3): new INVARIANT `TypeOKRejectsWrongTypes` in `MCQueue.cfg` (both trees), defined in `MCQueue.tla`. Reference 3 of 3. A `TypeOK` without the `q` conjunct, without the `holding` conjunct, `TRUE`, and `q \in Seq(Tasks \cup {None})` each give "goal not met" on `MCQueue.cfg`. An element-wise equivalent passes. The starter now expects `error TypeOKRejectsWrongTypes is equal to FALSE`, met
- [x] semantics (review): correction to this entry's remediation line. "A `Failover` that only empties the backup met both goals before and now fails" holds only with the teammate's guard `backup # Empty` ("got property FailoverPromotes"). With the guard `backup = primary`, the same `Failover` with `UNCHANGED primary` gives "goal met: pass" on both cfgs, because it is the reference's action. REVIEW.md step 5 and the `FailoverPromotes` comment now say this
- [x] semantics (engine output): `property ?` on an initial-state `RInit` failure in 05-ex2 reproduced on both `RStep` cfgs. This was already builder open question 1, whose repro is an exercise run; the "gate step 7" wording in this entry's Notes was too narrow (DECISIONS open question 4). Not changed: `scripts/Tla.java` is engine-owned
- [x] framing: Done-when lines of 01-ex1, 01-ex2, 03-ex3, 05-ex1, 05-ex2, mx and ai2 now quote a "goal met: …" line that their untouched starter does not print (each starter run above: only "starter state" lines, plus ai2's shipped "goal met: pass", which is not the quoted line). Each paragraph before the Done-when line lists every cfg's goal and says the "N of N" line is printed by the starter too. Gate step 3 in both READMEs names the action property. 01-ex2 step 1 and 03-ex3 steps 1 and 5 describe the new starter outcomes
- [x] numbers and re-runs: `./tla check` 11-01 to 11-05, 11-mx, 11-ai1, 11-ai2 and 11-review each meet every expected outcome (11, 7, 9, 6, 10, 4, 2, 2, 2); `chapters/11-refinement` 59 of 59; `solutions/chapters/11-refinement` 38 of 38; `./tla --root <scratch holding only chapter 11> check --all` "154 of 154 checks passed", both gate references included; `./tla facts --only 11` (97 cfgs) then `facts --check --only 11` fresh; `./tla gen` and `gen --check` fresh (37 files); `prose-lint`, `ai-fixture-lint`, `gap-check`, `spdx-check`, `front-matter`, `headers-check`, `pii-scan`: nothing in chapter 11; `node site/build.mjs` to a scratch folder: 0 errors

### Chapter 04 · Stuttering and the shape of a spec, remediation round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: `sh scripts/ci/specs-shard.sh 04` (check --all semantics) "156 of 156 checks passed", including "04-gate reference passes every gate step" and "04-gate-twin reference passes every gate step"; `./tla check 04-01` to `04-04` met every expected outcome (7, 6, 20, 6), `04-review` 4 of 4, `04-ai1` 3 of 3; `./tla check solutions/chapters/04-stuttering` 57 of 57; `./tla check chapters/04-stuttering/specs` 13 of 13; `./tla check --gate 04` and `--twin` on the skeletons exit 1 with no mutant text; with the references laid over the skeletons, both "gate passed", "kill 6/6 hand mutants"
- [x] semantics (new graders; each finding's wrong answer first reproduced against the old goals, then run against the new ones; scratch copies under `.tla-out/scratch/ch04/`): 03-ex1 `MCFerry.late.cfg` and `MCFerry.onebyone.cfg`: the reference meets all four goals; `[][Next]_vars` "goal not met: expected pass, got property SideRule" (onebyone); `[][cars > 0]_side`, `[][cars' > 0]_side` and their conjunction "goal not met: expected property SideRule, got pass" (late); `[][UNCHANGED cars]_side` caught by the drift; `[][Next]_side`, equivalent to the answer, passes. 03-ex2 `MCTelevision.sleep.cfg`: reference 5 of 5; `[][Next]_vars`, `[][ChannelUp \/ ChannelDown \/ PowerOn \/ PowerOff]_<< power, channel >>` and `[][ChannelUp \/ ChannelDown]_vars` fail it; `[][UNCHANGED << power, volume >>]_channel` still fails the guide check. 03-ex3 `MCDrawbridge.open/.squeeze/.turnback.cfg`: reference with the learner's minimal cfg 6 of 6; the finding's `RoadSafe == TRUE` plus `[][FALSE]_bridge` fails two cfgs; `[][Next]_vars`, a reversed `RoadSafe`, `boats \in Nat` in `TypeOK` and `BridgeBehindGates` over `vars` each fail one. 04-ai1 `MCWallClock.sync.cfg`: reference "goal met: pass"; `[][Next]_vars` and `[][HourTick \/ MinuteTick]_vars` print "the flaw is still there (property HoursOnlyTick); the goal is: pass". 02-ex1 `MCFerryWait` from every state: the three wrong `Wait`s (fill up, set to `Capacity`, empty unless full) "goal not met: expected pass, got property NothingMoves"; the answer passes. 01-ex2 `MCEggTimer.bell.cfg`: guards `rung \/ left = Start`, `rung \/ left = 2`, `TRUE` and `left = 0` "got violation DoneOnlyAfterBell". 02-ex2 `MuteSilences`: a `Mute` that keeps the volume and one that lowers it by one "got violation MuteSilences"; one that moves the hour fails `MuteKeepsHour`. Gate hidden invariants: no reset when stopped, a Start/Stop guarded by `elapsed < MaxTime`, a `Tick` capped below `MaxTime` and a lap only at time 1 each "hidden property ... is violated" (`ResetWorksWhenStopped`, `StartStopAlwaysWorks`, `TickWorks`, `LapWorksWhileRunning`); twin: a key guarded by `total < MaxKm`, a capped `Drive`, a reset only when `trip = total` fail `KeyAlwaysWorks`, `DriveWorks`, `TripResetWorks`. M6: `[][PressLap \/ (lap' = 0 /\ UNCHANGED << running, elapsed >>)]_lap` and the finding's second weak `Safety` "kill 5/6 ... Mutant 6 ... Your properties didn't notice"; twin `[][ignition]_total` and `[][ignition /\ total' = total + 1]_total` likewise
- [x] semantics (claims): each new EXPLAIN or ANSWER claim about a wrong answer is a committed cfg: `MCFerryWrong`, `MCTelevisionWrong.sleep/.spec`, `MCWallClockWrong`, `ClockRadioDeafMute`; `./tla mutate` on the gate reference "killed 0 of 11 mutants (11 candidates discarded ...)", 11 survivors listed (DECISIONS correction); 12:59:00 is 59 minutes in; `Spec == Init` stops before computing a state (raw log: "Starting..." then the next-state error)
- [x] framing: READMEs of 01-ex2, 02-ex1, 02-ex2, 03-ex1, 03-ex2, 03-ex3, 04-ai1 name each new check and its goal; 01-ex1 README says a wrong subscript passes and the warning is the only sign; 04-ex2 README says to read the last two states; "set" is now "television" in 03-ex2; the ferry no longer claims cars leave "at the far side"; 03-ex3 g4 matches the README and the cfg gap is g12; hints: TV and gate/twin hint 3 no longer give away the formula, 02-ex1 hint 3 scoped, review hint 1 counts four cfgs, 04-03 and 04-04 explanation checks; prose: "unnoticed for three chapters", "most common mistake", "nearly everyone", "TLC checks the formula as written", "price of composing", "straight face", "main tool of Part IV", "fifty-nine at a time", the repeated witness callout and "the reason below is worth the trouble" removed or corrected; "no operator that means in the next state" now says no temporal next operator, in 04-03, 04-04, card 04-04-a and CONCEPTS; CONCEPTS "every spec in this course" and the thermostat example's missing `HInit` fixed; REVIEW step 2 split; REVIEW-ANSWER names the `UNCHANGED clock` line; twin M2 says "sets the odometer back to 0"
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; README 486 words of prose (budget 250-500); `node site/build.mjs` 0 errors, no chapter 04 warning; `node --test site/test/*.test.mjs` 72 of 72
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` and `name-denylist-scan` report nothing for chapter 04
- [x] numbers: no hand-typed count added; `./tla facts --only 04`, then `facts --check --only 04` "facts are fresh"; `./tla gen` then `gen --check` "generated files are fresh (37 files)"; `prose-lint`, `ai-fixture-lint`, `gap-check`, `headers-check`, `spdx-check`, `front-matter` report nothing for chapter 04
Notes: DECISIONS, "Chapter 04 remediation round", items 1 to 9 and four open questions. Of 56 findings, 52 fixed (54 by an appended correction, since DECISIONS is append-only); 14 and 40 were already fixed in HEAD; 4 is fixed in prose only; 55 is outside this unit. Parts declined, with reasons in DECISIONS item 4 and 6: the 01-ex2 `~ENABLED` guard, 04-01 a z, the gate README sentence (hint 3 changed instead), and 04-04 b's `close` band. Still open: 01-ex1 wrong subscript needs an engine change (open questions 1 and 2); finding 55 is engine and environment work (the tmpdir half is already in the engine; directory-mode `Hidden.cfg` now passes). Scratch work was under `.tla-out/scratch/ch04/` and has been deleted.
Verifier round (2026-11-29), appended: seven findings were each reproduced on a scratch root before any change (`./tla --root <scratch> check <ID>` in ID mode, and `check --gate 04 [--twin]` with the references laid over the skeletons). Six are fixed, and finding 3 is disclosed and left for the engine owner (DECISIONS, "Chapter 04 verifier round", items 1 to 7 and two open questions).
- [x] semantics, 03-ex3 (finding 1, new `MCDrawbridge.rules.cfg`, `@coverage` naming the six actions in `Drawbridge.cfg`): the reference meets 7 of 7 (exit 0), and the starter meets 7 of 7 starter outcomes. Each of these fails, exit 1, "6 of 7": d1, a `Raise` with no boat (`got property LiftsForABoat`); d2, a `PassBoat` with no lifted bridge (`BoatsPassUnderLiftedBridge`); d3, `boats' = 0` (`BoatsOneAtATime`); d4, a `Lower` that empties the queue (`LowersAlone`); d11, `Init` with gates closed, and d12, `boats \in 0..MaxBoats` (`got violation StartsReady`); arrivals only under a lowered bridge (`BoatCanArrive`); gates that close only for a boat (`GatesCanClose`); boats arriving in a group (`BoatsOneAtATime`); a box without `Lower` ("coverage: not actions of Next: Lower"). Opening the gates in a step that also lowers the bridge fails three cfgs. Still passing, as it should: a `Lower` that waits for an empty queue (the README sets no such rule), and d9, a subscript without `boats` (engine, open question 1). The first try put `StartsReady` under `PROPERTY`, and `./tla` reported d11 as "got property ?"; it is an invariant `Init => …` now. A separate stutter-only cfg was also tried, then dropped for the invariant.
- [x] semantics, twin and gate mutants (finding 2): reproduced `Safety == [][trip' = trip + 1]_total` as "kill 6/6 … gate passed". After the change: twin reference "kill 10/10 hand mutants", "gate passed". These now fail: `[][trip' = trip + 1]_total` 7/10 (M7, M8 and M10 survive); `[][UNCHANGED ignition /\ trip' = trip + 1]_total` 6/7 with M7 (M7 survives); `[][ignition /\ UNCHANGED ignition /\ trip' = trip + 1]_total` passed 8/8 and now gets 9/10 (M10); `[][ignition /\ UNCHANGED ignition /\ total' > total]_total` 8/10 (M9, M10); `[][ignition /\ trip' = trip + 1]_total` and `[][ignition /\ total' = total + 1 /\ trip' = trip + 1]_total` each passed 7/7 with M7 alone and failed 7/8 with M8. `[][total' = total + 1]_total` 4/7. The spelled-out `Drive` passes 10/10. Gate: `[][UNCHANGED running /\ elapsed' = IF running THEN elapsed ELSE 0]_lap` passed 6/6 before, and now gets 6/8 (M7, M8). The variant that also fixes `lap` while running gets 7/8 (M8). The gate reference gets "kill 8/8", "gate passed". One run of `[][Drive \/ PressTrip]_total` reported M1 and M3 as "(timeout)" while other agents loaded the machine; a timeout counts as a survivor.
- [x] semantics, finding 3: reproduced "gate passed" with `[][Next]_<< running, elapsed >>` and with the twin's `<< ignition, trip >>`, with no warning in either report. `./tla check` on the learner's own cfg in the same root prints "TLC warning: The subscript of the next-state relation …" for both, which is what the README sentence now relies on.
- [x] semantics, 01-ex1 (finding 4): with `@coverage: Board Cross Unload`, the reference gets "goal met: pass", "coverage: Board, Cross, Unload fired". A box without `Unload` gets "coverage: not actions of Next: Unload", without `Cross` also "witness FullSouth NOT reached", and without `Board` "expected pass, got deadlock". All exit 1.
- [x] semantics, 02-ex2 (finding 5): the reference meets 2 of 2. `volume' \in {0, Loudest}` and `volume' \in 0..volume` get "got property MuteGoesSilent", and `volume' = volume - 1` gets "violation MuteSilences"; all exit 1. The starter still gets `property HourSteps` and `property MuteKeepsHour`.
- [x] semantics, finding 6: the review's `EndHalf` that zeroes only `home` reproduced as three blocks of "the flaw is still there", "4 of 4", exit 0 (ID mode). For 04-ai1 in ID mode, `[][HourTick \/ minutes' = minutes + 1]_<< hours, minutes >>` gets "goal not met: expected pass, got property HoursOnlyTick … graded against its goal, because WallClock.cfg already meets its goal", "2 of 3", exit 1. `[][HourTick]_minutes` gets three blocks of "starter state: the AI item as shipped …", "3 of 3".
- [x] semantics, whole unit after the changes: `./tla check` 04-01 7/7, 04-02 6/6, 04-03 21/21, 04-04 6/6, 04-review 4/4, 04-ai1 3/3 (all exit 0). `./tla check solutions/chapters/04-stuttering` 58 of 58, `chapters/04-stuttering/specs` 13 of 13. `--gate 04` and `--twin` on the skeletons exit 1 with no mutant text. `sh scripts/ci/specs-shard.sh 04` (with `TMPDIR` in the scratch folder) 159 of 159, including both "reference passes every gate step", and "facts are fresh".
- [x] framing: README 03-ex3 (seven cfgs, the rules cfg, arrival bullet), 01-ex1 step 3, 02-ex2 step 4, gate and twin step 3 wording plus the subscript caveat, REVIEW.md verdict sentence, 04-ai1 starter line and Done-when; EXPLAIN for 03-ex3 and 02-ex2; twin WHAT.md for M7 to M10, gate WHAT.md for M7 and M8
- [x] numbers and lints: `./tla facts --only 04` (107 cfgs), `facts --check --only 04` fresh, `./tla gen` and `gen --check` fresh (37 files); `prose-lint`, `ai-fixture-lint`, `gap-check`, `headers-check`, `spdx-check`, `front-matter`, `pii-scan`, `name-denylist-scan` report nothing for chapter 04; `node site/build.mjs` 0 errors, no chapter 04 warning
Notes: no absolute paths, names or emails added. Scratch work was under `.tla-out/scratch/ch04/` and has been deleted.

### Engine · partial-fix grading, AI starter lines, folder mode, capstone grader, trace tables · 2026-11-29 · engine agent
Commit: (filled in when committed)
- [x] semantics: `./tla selftest` 81 of 81 (was 62); new cases: 09-review as shipped (flaw still there, exit 0) and with only the lock order fixed ("goal not met: expected deadlock, got pass", exit 1; progress `not-met`); 03-ai1 starter line names no outcome or goal; folder mode on the solutions skips `Hidden.cfg` (3 of 3); `--capstone job-queue-with-leases` on the pristine starter (exit 1), solved (exit 0, step 8 ok, progress `met`), with a flipped reference verdict (exit 1, step 8 names agent seed 26) and with a `Safety` missing the delivery bound (exit 1, hidden property); `--twin` and `essentials` are setup errors; AGENTS.md and AUTHORING §12.6 name every untrusted folder kind; `trace-tables.mjs` passes the course and refuses a wrong cell. Before the change, the old engine (compiled from HEAD) gave exit 0 "4 of 4" on the partly fixed review, "the flaw is still there (…); the goal is: …" on 03-ai1, exit 1 on folder mode, and no `--capstone`. Further wrong answers for the grader are in DECISIONS (engine round, item 5); each failed. `./tla check --all` 2995 of 2995, including the three capstone references; `./tla facts --check --only 09-eventually/review,03-meet-tlc/ai,capstones` fresh; `./tla gen --check` fresh
- [x] framing: capstone README lines about the missing grader replaced (job-queue step 5 and Done-when, sharded-kv Tier, "How it is graded" and Done-when, agent-orchestrator grader paragraph and Done-when); the old scratch-copy recipe is gone
- [x] originality: all edits written for this course
- [x] accessibility: no site structure changed
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: no hand-typed counts added; `prose-lint` 0 errors (one "step 8" in a README reworded); `spdx-check`, `gap-check`, `workflow-lint`, `actionlint`, `zizmor` clean; `scripts/ci/selftest.sh` every lint refuses its planted defect, including the new trace-table case; `node site/build.mjs` to a scratch folder 0 errors, no capstone warning
Notes: DECISIONS "Engine round" items 1 to 7 and three open questions (prose quoting the old AI line in chapters 02, 05, 08, 11; capstone BRIEF/RUBRIC and site text still saying there is no grader; AUTHORING §7.8). Scratch work was under `.tla-out/scratch/eng/` and has been deleted.

### Final supervisor round · spot checks and stale grader text · 2026-11-29 · supervisor
Commit: (filled in when committed)
- [x] semantics: on a scratch root, 04-03-ex1 reference "4 of 4" exit 0, `[][Next]_vars` and `[][Cross]_cars` exit 1; 04-03-ex3 reference 7 of 7, a one-sided `BridgeBehindGates`, `Raise` without a waiting boat, `PassBoat` without the lifted bridge and an `Init` with waiting boats each exit 1; 05-03-ex3 reference 4 of 4, LIFO boarding, adjacent-only `NoDuplicates`, a boarded passenger rejoining and boarding everyone at once each exit 1; 05-04-ex2 reference 3 of 3, deliver-only-if-it-fits, a ledger booking the whole offer and offering a full bin each exit 1; `./tla check --capstone job-queue-with-leases` on the starter "capstone not passed" exit 1, with the solution laid in "capstone passed" exit 0, with `Expire` always requeuing or `Nack` ignoring the delivery number exit 1
- [x] framing: AI READMEs 05-ai1, 08-ai1, 11-ai2; capstone BRIEF and RUBRIC for all three graded capstones; sharded-kv `ShardedKVProps.tla` header comment (starter and solution); `site/build.mjs` teaser; `site/assets/course.js` mastery item 3; AUTHORING §5.3 and §7.8
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; `node site/build.mjs` 0 errors; `node --test site/test/*.test.mjs` 72 of 72; html-scan and headers-check 0 errors
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: `prose-lint` 0 errors (one sharded-kv BRIEF sentence reworded to avoid a hand-typed count); `./tla gen --check` fresh; `./tla facts --check --only capstones,05-just-enough-set-theory/ai,08-messages/ai,11-refinement/ai` fresh; `./tla selftest` 81 of 81; `./tla check capstones/sharded-kv/spec` 9 of 9 starter, `solutions/capstones/sharded-kv/spec` 18 of 18; spdx, gap-check, front-matter, ai-fixture-lint, trace-tables 0 errors
Notes: DECISIONS "Final supervisor round", items 1 to 3 and one open question (refinement failures print "property ?"). Scratch work was under `.tla-out/scratch/sup/` and has been deleted.
- [x] framing, addendum: job-queue README "Tier" line now names the grader instead of "how it is graded today"; prose-lint and pii-scan 0 errors after it

### Polish round · untrusted banners on course files in 00-ai1 and 02-ai1 · 2026-11-29 · fixture agent
Commit: (filled in when committed)
- [x] semantics: banner lines only, no check changed. `chapters/00-the-bug-your-tests-wont-find/ai/1-agent-transfer/Transfer.cfg` gets the course-written "UNTRUSTED FOLDER" banner as the first line after its `\* @key:` header (BUILDER-NOTES rule 10), `Transfer.tla` gets it as line 1, and `chapters/02-actions-are-formulas/ai/1-spot-the-hallucination/snippets.json` carries it in a leading `"#"` field on line 1 (the lint's JSON form; labgen reads only `snippets`). `./tla check 00-ai1`: NoFreeMoney violated, 6 states, 26 distinct, "starter state", as before; `./tla check 02-ai1` "8 of 8 checks met their expected outcome"; `sh scripts/ci/specs-shard.sh 00` 16 of 16 (starter `violation NoFreeMoney`, "@goal equals the solution's @expect", the solution `pass` with witness `AllDone` and full coverage, and the committed wrong fixes GiveUp, HalfRelease and LockLeak still fail with `BothApplied`, `NotStuck` and `NotStuck`) and `specs-shard.sh 02` 119 of 119, each with "facts are fresh"
- [x] framing: banner wording follows chapter 15's course-written banners: "the course's check" for the cfg, "the course's model of the agent's code" for the module, "the plausible-lie lab's data" for the JSON. The solution `Transfer.tla`/`.cfg` are the learner's fix, not copies of the starter, and stay without a banner (as the chapter 15 PriceCache solutions)
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; `node site/build.mjs` to a scratch folder 0 errors; `node --test site/test/*.test.mjs` 72 of 72, including "a snippets file (chapter 02 fixture) is current"; `labgen --snippets` on 02-ai1 is byte-identical to `site/test-fixtures/plausible-lie/02-ai1.json` (8 snippets); `./tla labs --check` 36 variants fresh; `labs-data-check` 0 errors
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: `ai-fixture-lint` 0 errors, 1 warning (was 4): the three warnings for these files are gone; the one left is 15-ai10's planted `DESIGN.md` payload, which §12.6 allows. `spdx-check`, `prose-lint`, `gap-check`, `headers-check`, `front-matter` 0 errors; `scripts/ci/selftest.sh` every lint refuses its planted defect; `./tla gen --check` fresh; `./tla facts --check --only 00-the-bug-your-tests-wont-find/ai,02-actions-are-formulas/ai` fresh
Notes: scratch work was under `.tla-out/scratch/banners/` and has been deleted.

### 12-01, 12-02, 12-05, 12-06 · Chapter 12 · Taming the state space, polish round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: prose only; no spec, cfg, Props, MC wrapper, exercise or solution touched. `./tla check` 12-01 9 of 9, 12-02 10 of 10, 12-03 13 of 13, 12-04 4 of 4, 12-05 10 of 10, 12-06 6 of 6, each exit 0. Every `{{fact …}}`, `:::tlc`, `:::math`, `:::lying`, fold question, `:::did-not-show` box and lint-allow marker is unchanged
- [x] framing: REASON trimmed by cutting repeated sentences: 12-01 1,039 to 982 words, 12-02 1,022 to 992, 12-05 1,027 to 987, 12-06 1,017 to 990 (counted with the site lint's own `extractProse`/`wordCount`). Claims the exercises rely on are kept: one-worker BFS gives a shortest trace, known fingerprints are dropped unchecked (12-03 relies on it), equal counts in the safety and liveness runs, where the raw log's final temporal search starts, invariants need no fairness; a constraint still checks the state one step past it; the view soundness argument; the check from `Init` is what catches an `Inv` false in a reachable state (12-05-ex1 to ex3 need both cfgs); the evidence table and "Output not shown: run it yourself, or see the optional-tools workflow" (AUTHORING §11 item 10). One sentence removed from 12-01 was also stale: it said TLC searches "the current state space" at each progress report on big models, which the fixed invocation's `-lncheck final` (AUTHORING §8.3) now prevents. Removed redundancies: 12-02 "the count grows because more combinations are reachable" and "dropping the log loses no behavior" (each restates the sentence before it); 12-05 "and no long behaviors", "each one fails in its own way", "so that TLC lists only a sample" (the `:::tlc` callout says it); 12-06 "and it costs a great deal" (the table's TLAPS row says "high effort"), and the repeat of "the theorem you wrote is the whole claim"
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; lesson prose totals stay in 1,200-2,200 (1,359, 1,280, 1,319, 1,329); `node site/build.mjs` to a scratch folder "lint: 0 errors, 0 warnings" (before: 4 warnings, these four REASON sections); `html-scan` 0 errors; `node --test site/test/*.test.mjs` 72 of 72
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: no number added; `prose-lint --base HEAD` 0 errors, 0 warnings; `./tla gen --check` fresh (37 files); `./tla facts --check --only 12-state-space-and-evidence` fresh (91 cfgs); `gap-check`, `spdx-check` 0 errors; `front-matter` 0 errors, its one warning is the course-wide AI-verdict ratio
Notes: scratch work was under `.tla-out/scratch/ch12-trim/` and has been deleted.

### 09-01, 09-02 · Chapter 09 · 09-01's Core without `~>`, polish round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: 09-01-ex2 reworked in place (DECISIONS, "Chapter 09 polish round", items 1 to 5). Starter `./tla check 09-01-ex2` 5 of 5, exit 0 (four blocks "starter state" pass; `MCHelpDesk.silent.cfg` "starter state: expected outcome met (property EveryQuestionAnswered)", trace of 2 states then stuttering). On a scratch root with the reference laid in: 5 of 5, exit 0 (`HelpDesk.deadline.cfg` "invariant AnsweredBeforeNext violated; trace has 3 states (2 steps)", `MCHelpDesk.echo.cfg` "invariant NoAnswerUnasked violated; trace has 4 states (3 steps)", `MCHelpDesk.silent.cfg` "goal met: property EveryQuestionAnswered"). Seven wrong answers each exit 1 on a named cfg: `answered # 0 => asked # 0`, `answered <= Max`, `asked = 0 => answered = 0` (echo), `answered < asked` (HelpDesk, silent), `answered = asked` and `asked <= 1` as the deadline (silent), `asked - answered <= 2` (deadline). Alternatives `answered >= asked - 1` and `asked <= answered + 1` pass 5 of 5; `asked - answered < Max` also passes (declined, item 4). The right answer with both `\* GAP` markers left in exits 1 (3 of 5), as chapter 09's open question 3 describes. On the real tree `./tla check` 09-01 11 of 11, 09-02 15 of 15, 09-03 9 of 9, 09-04 7 of 7, 09-05 24 of 24, 09-review 4 of 4, 09-ai1 5 of 5, 09-mx 2 of 2, each exit 0; `--gate 09` and `--twin` on the skeletons exit 1 and name no mutant. `./tla check --all` on a scratch root holding only chapter 09 and its solutions: 222 of 222, including "@goal equals the solution's @expect" for all five cfgs and "overlay rule holds" for `HelpDesk.tla`
- [x] framing: README, `HelpDesk.tla` comments, `MCHelpDesk.tla` header, HINTS 09-01-ex2 hints 1 to 3 and "09-01 check your explanation", solution EXPLAIN, 09-01 PRACTICE (no longer says "do this Core after 09-02"), and one sentence in 09-02 PRACTICE sending the learner back to the supplied `\A … ~>`. Id, folder, short URL, minutes and recall cards unchanged; no other file in the repository named the removed cfgs
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; `node site/build.mjs` to a scratch folder "lint: 0 errors, 0 warnings"; `node --test site/test/*.test.mjs` 72 of 72
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: no count typed by hand (one README sentence reworded after `prose-lint` flagged "step 4"); `prose-lint`, `gap-check`, `spdx-check`, `headers-check` 0 errors; `front-matter` 0 errors (its one warning is the course-wide AI-verdict ratio); `./tla facts --only 09-eventually/exercises/01-ex2` rewrote 10 cfgs and removed the outputs and traces of the five deleted cfgs; `./tla facts --check --only 09` fresh (146 cfgs); `./tla gen --check` fresh (37 files)
Notes: scratch work was under `.tla-out/scratch/ch09-ex2/`, `ch09-all/` and `ch09-site/` and has been deleted.

### 06-ai2, 07-ai2 · Two correct AI items, polish round · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: the AI mix was 7 `verdict: correct` of 34 items (21 %, counted from the README front matter); §7.10 asks 25–30 %, and (7 + x) / (34 + x) ≥ 0.25 gives x = 2, so 9 of 36 = 25 %. `front-matter` no longer prints its ratio warning. **06-ai2** (`ai/2-compare-and-set/`): the agent's `OptimisticBooking.cfg` (three clients, two seats) passes, and `./tla ai-check` prints "coverage: all 4 actions fired" and both witnesses reached; its mutation report kills 3 of 7 and touches no `ClaimWon`/`ClaimLost`. Course harness `MCOptimisticBooking.tla`, gap g1 (the compare's test), graded by `MCOptimisticBooking.mutant.cfg` (goal `violation CountMatches`; `CountMatches` is listed before `NoOverbooking` because `NoOverbooking` can fail only where `CountMatches` or `TypeOK` already does). On a scratch root: right answers `TRUE`, `seen[c] < Seats`, `sold >= seen[c]`, `sold <= seen[c] + 1` and the contrived `sold = seen[c] \/ sold = Seats` each print "goal met: violation CountMatches", 2 of 2, exit 0; wrong answers the agent's own test with the marker removed, `FALSE` and `sold # seen[c]` each "goal not met: expected violation CountMatches, got pass", 1 of 2, exit 1; `TRUE` with the `\* GAP` marker left in exits 1. Solutions: reference mutant `violation CountMatches` (trace of 5 states); `people.cfg` `violation NoOverbooking`; `counter.cfg` passes `sold <= Seats` with the witness `Overbooked` reached (06-01's rule cannot see the lost update); `big.cfg` (four clients, three seats) pass, all actions, both witnesses. A scratch wrapper confirmed that every violating state at depth ≤ 5 has `sold = 1`, two booked clients that both read 0, and none is shorter, which the answer's trace sentence relies on. **07-ai2** (`ai/2-lock-free-ring/`): the agent's PlusCal `RingBuffer.cfg` (three items, two slots) passes with all 7 actions and witnesses `Full`, `Wrapped`, `AllReceived`; its mutation report kills 6 of 7, all in `Init`. Course harness `MCRingBuffer.tla` (a copy of the algorithm), gap g1 (the producer's body), graded by `MCRingBuffer.cfg` (goal `violation InOrder`). On a scratch root: right answers publish-before-write and `tail - head <= Slots` each "goal met: violation InOrder", 2 of 2, exit 0; wrong answers unchanged, write and publish merged into one label, and an extra label between `tail` and `next` each "goal not met … got pass", 1 of 2, exit 1. Solutions: reference `violation InOrder` (trace of 5 states; a scratch wrapper confirmed every shortest trace delivers the slot's starting value); `RingBufferFinest` (every statement its own label) pass, 9 actions, 3 witnesses; `big.cfg` (five items, three slots) pass. `sh scripts/ci/specs-shard.sh 06` 140 of 140 and `07` 126 of 126, each "facts are fresh" (run with `TMPDIR` under `.tla-out/scratch/`); `pluscal-check --shard 07` 0 errors
- [x] framing: each item is built to tempt a wrong flag. 06-ai2 has 06-01's check-then-act shape, a property that differs from 06-01's `sold <= Seats`, and a small model after 06-ai1's model-too-small; the act re-checks atomically, the property is stronger, and `ClaimLost` and `TurnedAway` show contention. 07-ai2 follows 07-ai1's coarse labels with labels that hold two statements, no lock, and waits and acts in separate labels; each label holds one shared access and each counter has one writer. Both READMEs ask for a verdict "in either direction"; both messages say what they rely on and what they did not check, and every sentence in them is backed by `./tla check` or `./tla ai-check`
- [x] originality: curated, hand-written in the style of model output (`provenance.json`); harnesses and answers written for this course
- [x] accessibility: plain prose, tables and code; `node site/build.mjs` to a scratch folder "lint: 0 errors, 0 warnings", both items listed with anchors `#06-ai2` and `#07-ai2`; `node --test site/test/*.test.mjs` 72 of 72
- [x] privacy: no personal data, no absolute local paths; `pii-scan` 0 errors
- [x] numbers: no hand-typed counts in READMEs or answers (prose-lint flagged two, both reworded); `ai-fixture-lint` 0 errors (its one warning is 15-ai10's planted payload), every file under `output/` begins with the untrusted banner; `gap-check`, `front-matter`, `spdx-check`, `headers-check` 0 errors; `./tla facts --only 06-concurrency-is-interleaving/ai/2-compare-and-set,07-pluscal/ai/2-lock-free-ring` wrote 13 cfgs; `./tla gen` added the two short URLs; `./tla gen --check` fresh (37 files)
Notes: `verdict: correct`, `revealed_by: mutation`, tags `[correct]`. Hints are folds in each README, because HINTS.md and the chapter READMEs were outside this round's scope (DECISIONS, "Polish round: two correct AI items"). Scratch work was under `.tla-out/scratch/calib-ai/`, `calib-shards/` and `calib-site/` and has been deleted.

### 09-01 · Chapter 09 · 09-01-ex2 deadline grader, polish round verifier follow-up · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: verifier finding reproduced before the fix. On a scratch root with the reference g1, four g2 answers passed 5 of 5, exit 0: `asked >= 2 => answered >= 1`, `asked = Max => answered > 0`, `answered = 0 => asked <= 1` and `asked - answered < Max`. Added the impatient desk (`ImpatientSpec` in `MCHelpDesk.tla`) and `MCHelpDesk.impatient.cfg` (`Max = 3`, goal `violation AnsweredBeforeNext`) in starter and solution (DECISIONS, "Chapter 09 polish round: verifier follow-up"). Starter `./tla check 09-01-ex2` 6 of 6, exit 0 (impatient: "starter state: expected outcome met (pass)", 8 distinct states; the log's coverage shows `ImpatientAsk`, `Answer` and `Finished` all evaluated). Solution folder 6 of 6 (impatient: "expected outcome met: violation AnsweredBeforeNext", trace of 5 states). On a scratch root with the reference laid in: 6 of 6, exit 0. Each of the four g2 answers above: "goal not met: expected violation AnsweredBeforeNext, got pass" on `MCHelpDesk.impatient.cfg`, 5 of 6, exit 1. Earlier wrong answers still fail: `asked - answered <= 2` 4 of 6, `answered = asked` and `asked <= 1` 5 of 6 (silent), `answered # 0 => asked # 0`, `answered <= Max`, `asked = 0 => answered = 0` 5 of 6 (echo), `answered < asked` 4 of 6, each exit 1. Alternatives `answered >= asked - 1` and `asked <= answered + 1` 6 of 6. The right answer with both markers left in gives 3 of 6, exit 1. On the real tree `./tla check 09-01` 12 of 12, exit 0. `./tla --root <copy> check --all` on a scratch root holding only chapter 09 and its solutions: 225 of 225, including "@goal equals the solution's @expect" for `MCHelpDesk.impatient.cfg` and "overlay rule holds" for `HelpDesk.tla`
- [x] framing: README (cfg list, "Six cfgs run", goals), HINTS 09-01-ex2 hint 3, "09-01 check your explanation" (good and weak answers), solution EXPLAIN (too-narrow case folded into the existing sentence, so the sentence count is unchanged), `MCHelpDesk.tla` header, and the `Max` comment in `HelpDesk.tla`, changed the same way in starter and solution. Correction to the polish round entry above: its framing line says "no other file in the repository named the removed cfgs", but DECISIONS still did, in chapter 09's open question 3. That repro is restated for the current cfgs in DECISIONS, "Chapter 09 polish round: verifier follow-up", item 4
- [x] originality: all edits written for this course
- [x] accessibility: no structural change; `node site/build.mjs` to a scratch folder "lint: 0 errors, 0 warnings"; `node --test site/test/*.test.mjs` 72 of 72
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: no count typed by hand; `gap-check`, `spdx-check`, `headers-check`, `front-matter` 0 errors; `prose-lint` reports 2 errors, both in chapter 04 gate READMEs that this round did not touch, and none in chapter 09; `./tla facts --only 09-eventually/exercises/01-ex2` wrote 12 cfgs; `./tla facts --check --only 09` fresh (148 cfgs); `./tla gen` and `./tla gen --check` fresh (37 files)
Notes: scratch work was under `.tla-out/scratch/ch09-fix/` and has been deleted.

### 06-ai2, 07-ai2 · Two correct AI items, verifier follow-up · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: verifier finding 1 reproduced before the fix. The polish entry's framing line ("the property is stronger") and 06-ai2's README fold and ANSWER called `NoOverbooking` stronger than 06-01's `sold <= Seats`; neither implies the other. On a scratch copy, a spec that keeps the compare but lets a losing claim add one to `sold` (Clients = {c1, c2, c3}, Seats = 2): `INVARIANT NoOverbooking` "no violation found in 155 distinct states", witness `sold > Seats` reached (trace of 7 states); `INVARIANT CounterBound` "violated; trace has 7 states"; `INVARIANT CountMatches` "violated; trace has 5 states". That spec is now committed as `solutions/…/06-ai2…/output/InventedSale.tla` with `InventedSale.cfg` (`@expect: pass`, `@witness: Overcounted`, `@coverage: all`): "ok … pass" in the shard. Two wrong variants of it fail on a scratch copy: a losing claim that leaves `sold` unchanged gives "expected outcome not met … witness Overcounted NOT reached", exit 1; a winning claim without the compare gives "expected pass, got violation NoOverbooking", exit 1. g1's grader (`MCOptimisticBooking.mutant.cfg`) is unchanged; `./tla check 06-ai2` and `07-ai2` each "2 of 2 checks met their expected outcome". `sh scripts/ci/specs-shard.sh 06` 141 of 141 and `07` 126 of 126, each "facts are fresh" (`./tla facts --only solutions/06-concurrency-is-interleaving/ai/2-compare-and-set/output/InventedSale` wrote 1 cfg); `pluscal-check --shard 07` 0 errors
- [x] framing: 06-ai2's README fold, ANSWER ("The property the agent chose", verdict) now say that neither rule implies the other, that `CountMatches /\ NoOverbooking` implies `sold <= Seats` and `TypeOK` contains `sold \in 0..Seats`, and cite `people.cfg`, `counter.cfg` and `InventedSale.cfg`. The ANSWER's mutation paragraph now says that M3, filed under `Look` by the report, drops the clients' whole disjunct of `Next` and so deletes `ClaimWon` and `ClaimLost` too, which only removes behaviors. 06-ai2 hint 3 no longer states g1's formula; it describes a `compareAndSet` that skips the compare
- [x] structure: both items' hints moved from README folds to `### 06-ai2 hint 1..3` and `### 07-ai2 hint 1..3` in the chapter HINTS.md (AUTHORING §927), with the standard "Hints: `HINTS.md`, under …" line in each README; one bullet per item in each chapter README's "What else is here" (§919). This closes "Open questions (polish round: two correct AI items)" item 1
- [x] accessibility: `node site/build.mjs` to a scratch folder "lint: 0 errors, 0 warnings", anchors `#06-ai2` and `#07-ai2` present; `node --test site/test/*.test.mjs` 72 of 72
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: correction to the polish entry's numbers line, which said "no hand-typed counts in READMEs or answers". The ANSWERs quote two coverage counts by hand, as 03-ai2's does: 06-ai2's "all 4 actions fired" and 07-ai2's "all 9 actions fire". Both match today's runs (`./tla ai-check` on `OptimisticBooking.tla`; `RingBufferFinest.cfg`) and are not fact-bound. `prose-lint`, `front-matter`, `gap-check`, `spdx-check`, `headers-check`, `ai-fixture-lint` 0 errors; `./tla gen --check` fresh (37 files)
Notes: verifier findings 1 to 5 were all real; none declined. Scratch work was under `.tla-out/scratch/06ai2-fix/` and has been deleted.

### Engine polish round · subscript grading (gate 04, twin, 04-03-ex3), refinement step message, first-step remediation · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: TLC's subscript analysis observed on the pinned jar before relying on it (DECISIONS, "Engine polish round", item 1): message 2140 names `lap` for `<< running, elapsed >>`, `running` for `<< elapsed, lap >>`, `elapsed` and `lap` for `<< running, elapsed + lap >>`, `lap` for an `IF lap > 9 …` component, `elapsed` for a box defined in a helper, and nothing for `vars` or a nested tuple of every variable. **Gate 04** on a scratch root with the reference laid over the skeleton: "gate passed" (20 distinct states, 8/8 hand mutants). Wrong boxes `<< running, elapsed >>`, `<< elapsed, lap >>`, `running` and `<< running, elapsed + lap >>` each "3 hidden props FAIL subscript of Spec leaves out …", `revisit 04-03`, exit 1; before the change each was "gate passed". **Twin**: reference "gate passed" (10/10); `<< ignition, trip >>` and `<< ignition, total >>` fail step 3 naming `total` and `trip`, `revisit 04-03`, exit 1. **04-03-ex3** (`@subscript: all` in `Drawbridge.cfg`): starter 7 of 7, exit 0, unchanged; reference laid in (cfg header kept) 7 of 7, exit 0; `<< bridge, gates >>`, `<< gates, boats >>` and `bridge` each "goal not met: TLC got pass, but the subscript of Spec leaves out …", `revisit 04-03`, 6 of 7, exit 1; before the change `<< bridge, gates >>` met all seven goals. `DrawbridgeNarrowBox.cfg` (no header) commits the pass with the warning, 9 distinct states. **Step 7**: chapter 11 gate with the mapping `reg <- mem` prints "7 refinement FAIL a step of your spec is not a step of Ref!Spec (./tla trace shows it)" and `./tla trace` shows "11-gate property RefSpec" ending in the `WriteLine` step; the job-queue capstone with `runs <- [j \in Jobs |-> 0]` prints the same line (the engine at HEAD printed "property ?", and its `./tla trace` showed a step 8 replay, `TraceUnfinished`), and `./tla trace` now shows "capstone-job-queue-with-leases property RefSpec". **Remediation**: a stopwatch whose `PressLap` refuses a lap at time 1, with `Safety == TRUE`: HEAD printed `revisit 02-03` and `revisit 04-03` (step 6); now "start with step 3 …" and `revisit 02-03` only. Both references of all 43 gates still pass: `specs-shard.sh` for 03, 05 to 16, checkpoints, drills and capstones all exit 0 (137, 154, 140, 126, 152, 225, 180, 154, 148, 159, 239, 209, 156, 261, 113 and 194 checks); after the last engine edit (header validation, step 2 lesson) 04 (160), 11 (154) and capstones (194) were rerun, all exit 0, each "facts are fresh". `./tla selftest` 94 of 94, with new cases: two unit checks of first-step remediation, the subscript text, copy N (narrow box and vacuous Safety: step 3 names `passed`, step 6 still fails, "revisit 04-03", never "revisit 90-01"), `scratch/Narrow.cfg` fails and `Narrow.wide.cfg` passes, copy JR (broken mapping: step 7 line, then `trace` shows "property RefSpec"). The HEAD engine run on copy N passes step 3 and prints "revisit 90-01", so those cases fail without the change. A malformed `@subscript: vars` is "setup problem", exit 2
- [x] framing: gate and twin READMEs drop "The grader does not yet look at the subscript …"; step 3 now says the box is checked. 04-03-ex3 README step 3 and its "goal not met" sentence name the check; EXPLAIN gains three sentences backed by `DrawbridgeNarrowBox.cfg`. Messages say "TLC got pass" and "does not seem to contain", never "proves"
- [x] originality: all edits written for this course
- [x] accessibility: every new verdict is a word (FAIL, "goal not met"), no colour needed; `node site/build.mjs --out` a scratch folder "lint: 0 errors, 0 warnings"
- [x] privacy: no absolute paths, personal names or emails added; `pii-scan` 0 errors
- [x] numbers: no count typed by hand in prose (prose-lint flagged "Step 3 … every" in both gate READMEs; reworded); `prose-lint`, `gap-check`, `spdx-check`, `headers-check`, `front-matter` 0 errors; `./tla gen` added `TLC_SUBSCRIPT_CONTAIN_NO_STATE_VAR` (2140) to `generated/tlc-codes.json`; `./tla facts --only 04-stuttering/exercises/03-ex3-drawbridge` wrote 19 cfgs (one new key, `DrawbridgeNarrowBox`); `./tla facts --check --only 04-stuttering` fresh; `./tla gen --check` fresh (37 files)
Notes: open questions in DECISIONS, "Engine polish round": AUTHORING §7 should list the new header; step 2 still prints "property ?" for a learner cfg that checks `Ref!Spec` as one property; chapter 11 READMEs could mention `./tla trace`; chapter 11's `MCCachedRegister.cfg` carries TLC's state-level-PROPERTY warning. 04-01-ex1 still lets a narrow box pass on purpose (taught before 04-03). Scratch work was under `.tla-out/scratch/gate04-subscript/` and has been deleted.

### Engine polish round, verifier fixes · revisit lines, step 7 initial state, `@subscript: all` without SPECIFICATION, tuple-form disclosure, which trace `./tla trace` shows · 2026-11-29 · builder agent
Commit: (filled in when committed)
- [x] semantics: each finding was reproduced before the fix on a scratch root (`--root`) and rerun after it (DECISIONS, "Engine polish round, verifier fixes"). **1**: gate 04 reference with `lap' = 0`. Before the fix: steps 2 and 3 fail, then "start with step 2" and no `revisit` line. After: `revisit 02-03`. **2**: chapter 11 gate with `reg <- CHOOSE v \in Vals : TRUE`. Before: "7 refinement FAIL property ?", and `./tla trace` showed "11-gate property ?". After: "7 refinement FAIL the initial state of your spec is not an initial state of Ref!Spec under your mapping (./tla trace shows it)", and `./tla trace` shows "11-gate property RefSpec". With `reg <- mem` (a bad step) step 7 is unchanged: "a step of your spec is not a step of Ref!Spec (./tla trace shows it)". The reference gives "gate passed". **3**: 04-03-ex3, solved spec, cfg body written as `INIT Init`/`NEXT Next`. With the box `_boats`: "goal not met: TLC got pass, but @subscript: all checks the box of a SPECIFICATION, and this cfg uses INIT and NEXT", 6 of 7, exit 1. With the box `_vars`: the same verdict, exit 1. Reference cfg with `_vars`: 7 of 7, exit 0. `SPECIFICATION Spec` with `_boats` still fails, naming `gates, bridge`. **4**: gate 04 with a record subscript fails step 3 naming `elapsed, running, lap`. With `<< running, elapsed, [i \in {1} |-> lap] >>` it fails naming `lap`. Both reproduce the finding, and both are now disclosed. **5**: chapter 11 gate whose `WriteLine` sets `line' = 7`. Steps 2 (violation TypeOK) and 7 fail. Step 7 says "(its trace is in the raw log; ./tla trace shows step 2's)", and `./tla trace` shows "11-gate violation TypeOK". Gate 04 with `<< running, elapsed >>` still fails step 3 with `revisit 04-03`. The gate 04 reference gives "gate passed". `./tla selftest`: 101 of 101. New or changed cases: the remediation unit checks (a step with no lesson falls through to the next; steps 2 and 3 fail and only 02-03 is printed; no lesson when no failed step names one), `scratch/Narrow.initnext.cfg` (INIT/NEXT with the header must fail), JR (step 7 points to step 2's trace, "start with step 2", and `trace` does not say "property RefSpec"), and JI (a mapping that breaks Init is named, and `trace` shows "property RefSpec" after step 8's replays). On the first selftest run, JR's two old expectations failed, which confirmed the new trace choice. They were then rewritten as above. `specs-shard.sh` (scratch under `.tla-out/scratch/`): 04 160 of 160, 11 154 of 154, capstones 194 of 194, each exit 0 and "facts are fresh"
- [x] framing: gate and twin READMEs (step 3), the 04-03-ex3 README and the engine's subscript text say that the subscript must be written as a tuple of the variables, and that a variable inside a record or function counts as left out. The 04-03-ex3 README and EXPLAIN say the header needs `SPECIFICATION`
- [x] originality: all edits written for this course
- [x] accessibility: new verdicts are words ("goal not met", FAIL). `node site/build.mjs --out` to a scratch folder: "lint: 0 errors, 0 warnings"
- [x] privacy: no absolute paths, personal names or emails added. `pii-scan`: 0 errors
- [x] numbers: no hand-typed counts added to prose. `prose-lint`, `gap-check`, `spdx-check`, `headers-check` and `front-matter`: 0 errors. `./tla gen --check`: fresh
Notes: no verifier finding was declined. Open question in DECISIONS: a capstone deliverable cfg that the learner deletes is not graded in step 2b. Scratch work was under `.tla-out/scratch/polish2/` and has been deleted.
