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
