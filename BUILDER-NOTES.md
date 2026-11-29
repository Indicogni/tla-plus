<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Builder notes: what chapters 00 and 03 taught us

For whoever builds chapters 01, 02 and 04 to 16. `AUTHORING.md` stays binding; this file records what went wrong in the first two chapters, so that you start from the fixed version. Copy chapter 03, file by file.

## The bar

A motivated engineer should be able to run every command a lesson gives and see what the lesson says they will see, word for word. If a sentence says what TLC or `./tla` prints, it has to be true, and generated. If you are unsure, you are not done.

## Rules learned the hard way

1. **No claim rests on a run you did by hand.** Sentences backed by one scratch run all came back in review. If prose depends on an outcome, commit the model with an `@expect` and quote it through `{{fact}}` or `:::expected`. Examples: `specs/ReorderedKitchen`, `TransferHalfRelease.masked.cfg`, `KitchenMeasures.typeok.cfg`.
2. **A goal of `violation X`, where the learner writes `X`, needs a second cfg that must pass.** Without one, `small = 0` meets the goal "violation EmptyOrFull". Copy `02-ex1-never-four/KitchenMeasures.grader.cfg`: other constants, where the right predicate passes and the wrong ones you can think of fail. Try three wrong answers.
3. **Describe a trace only in ways that hold for every shortest trace.** Which of two equally short traces TLC prints is its own tie-break. If the prose names who moved first, check it with a wrapper like `solutions/chapters/00-…/specs/MCTransferTrace.tla`: an invariant over every violating state at `TLCGet("level") <= k`.
4. **Quote `./tla`, not your memory of it.** Copy lines from `generated/out/`. Embedded output leaves out the `raw log:` and `hints:` lines, so never write "the last line above". Write "in your terminal, the `raw log:` line".
5. **A pass with a failed coverage or witness check now prints "goal not met".** Do not write READMEs that explain around the old "goal met" line. The README's `Done when:` line is enough.
6. **A witness has to need the real work.** `BigEmpty` (true in the initial state) and `BothFull` (two fills) were both "reached" by broken specs. Pick a state the system reaches only by doing its job, and name two witnesses if one cannot exercise every action.
7. **Every starter outcome teaches something.** In chapter 03, the starters stop with an error (an unassigned constant), a `coverage-gap`, or a vacuous pass with TLC's own "constant-level formula" warning. A starter that fails for a boring reason wastes the learner's first run.
8. **Gates do not give away `Safety`.** The prose states the owner's sentence ("no item leaves the machine unpaid"). Hint 3 names the variables, never the relation. Each `WHAT.md` is one line in a teammate's voice that teaches after a failed attempt without solving it.
9. **`CHECK_DEADLOCK FALSE` needs a reason about the system.** "Both transfers finish and nothing else can happen" is a reason. "TLC kept complaining" is the bug the review in 03 is about. Say in the comment what real deadlock the switch would also hide.
10. **Untrusted folders carry banners.** Every file under `ai/*/output/` and every teammate file in `review/` starts with the untrusted banner. In a `.cfg` the `\* @expect:` header comes first and the banner is the first line after it. Task text (`README.md`, `REVIEW.md`) says in its first line that it is not a fixture.
11. **Facts only, and say states or steps.** Every count goes through `{{fact key field}}`. A `lint-allow: number` marker is allowed for a derivation from the constants, and only next to the fact that confirms it. Write "a trace of k states (k − 1 steps)". Write transfer names as `T1` in backticks, so that the number lint leaves them alone.
12. **Choice labels cannot hold facts.** `./tla gen` copies them into `PREDICT.md` verbatim. Prefer a `number` commit. If you need digits in labels (00-03 b), add the marker, explain it, and print the facts in the reveal.
13. **Small number answers break the `close` band** (10 % of 8 admits only 8). Lead the `other` band with the likeliest wrong answer, usually states counted as steps.
14. **Time is a budget, not a guess.** Warm-up 5 minutes, Core 8, lesson `minutes` at most 45. Prose is 1,200–2,200 words, REASON 500–1,000, README 250–500. Over budget: move material into a fold or CONCEPTS, never out of COMMIT or the reveal.
15. **Tag the misconception, not the topic.** Use the tags in `site/misconceptions.json`. If none fits, add a local tag there in the same change, with a one-line definition. Chapter 00's loose tags nearly shipped because nobody owned that file.
16. **One lesson ID can run several cfgs.** `./tla check 00-03` prints three blocks, and one of them spoils the Core prediction. When that happens, tell the learner which block to read first, or give the full cfg path in LAB.
17. **Generated files are course-wide.** `./tla gen` and `./tla facts` rewrite every chapter's outputs; never hand-edit them.
18. **Labs must not do the exercise for the learner.** The interleavings lab can mark bad leaves, but 00-02 asks the learner to count them, so it does not. Decide per lesson whether marks help or spoil.

## Recall cards later chapters must supply

Chapter 03 already recalls these ids. Chapters 01 and 02 must create cards with these ids and topics, or the RECALL beats in 03 are wrong:

- `01-03-a` and `01-03-b`: why a behavior never ends (termination is a final state repeated by stuttering).
- `02-01-a`: what a primed variable means.
- `02-02-a`: what an action says about a variable it does not mention.
- `02-03-a`: what `\/` does inside an action.
- `02-04-a`: reading `/\` and `\/` as filters.

## Patterns to copy from chapter 03

- **One small module per failure.** `TypoKitchen`, `MergedKitchen`, `DriftingThermostat` and `StuckThermostat` each show one way a check misleads. Do not hang flags off the main spec.
- **Fold questions that make the learner write first.** "Write something before opening: this run reports fewer distinct states than the passing run in 03-01. Why?"
- **REASON opens by quoting the wrong answer.** "If you picked 'no violation', you did what every engineer does in a design review: you ran the numbers in your head, found it hard, and concluded it was impossible."
- **Every pass ends in the long, true sentence.** "TLC found no violation of `TypeOK` or `Comfortable` in the model with `Target = 20` and `Band = 2`, in which every action fired and both witnesses were reached."
- **Each AI item is flawed with a goal, or correct with evidence** (witnesses, coverage, killed mutants), and its message is calibrated enough to be believable.

## Tone

Short sentences, "you", dry. These lines set the register:

- "TLC has no head. It enumerates."
- "And TLC said 'no error' with a straight face."
- "A failing run's numbers describe how far TLC got, not the size of the model."
- "The fact is true and the conclusion does not follow."

No hype, no exclamation marks, never "TLC proves" or a minimising "just". When something is hard, say so once, then help.

## Verification before you report

Set Java first (`export TLA_JAVA=<jdk>/bin/java`), then run all of these from the repository root:

```sh
./tla check NN-LL            # every lesson, as a learner sees it: exit 0
./tla check NN-review && ./tla check NN-ai1 && ./tla check NN-ai2
./tla check --gate NN && ./tla check --gate NN --twin   # skeleton: exit 1, no mutant text
./tla check --all            # every committed cfg, solution, overlay rule, gate reference
./tla facts && ./tla gen && ./tla labs
./tla facts --check && ./tla gen --check && ./tla labs --check
./tla selftest               # after any engine change
node site/build.mjs          # 0 lint errors; read every warning in your chapter
node --test site/test/*.test.mjs
```

Then walk the chapter as a learner. Copy the repository to a scratch folder and use `./tla --root <copy> check NN-LL-exK`. For each exercise, try the right answer, a plausible wrong one, and the right one with the `\* GAP` marker left in. Open the built pages at desktop and phone width, and compare every `:::expected` block with your terminal. Search changed files for absolute paths and names, append your AUDIT-LOG entry, and record each deviation in DECISIONS.
