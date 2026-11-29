<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Rubric · Your system

This capstone is self-checked. No CI job grades it, because no CI job can see your system. The tools still decide everything a tool can decide: whether a cfg meets its `@expect`, whether a witness is reached, whether a mutant dies, whether a log is accepted. You decide the rest, against this rubric. An honest 2 teaches you more than a generous 3.

Score from the files, not from memory. If you cannot point at the file, the line or the command that shows a level, you are not at that level yet.

`example/RUBRIC-SCORED.md` is this rubric filled in for the worked example, a webhook relay. Read it before you score your own.

## Part 1: Must-haves

Check these before you score anything. Each one is yes or no.

| # | Must-have | How to check it |
|---|---|---|
| 1 | Every cfg in `my-system/` meets its `@expect` | `./tla check my-system/<file>.cfg` for each one, exit 0 |
| 2 | Every passing cfg names witnesses that need real work, and coverage is `all` (or `off` with a reason) | Read the headers. Then ask of each witness: could a spec that does nothing, or does half the job, reach it? |
| 3 | There is a safety cfg, a liveness cfg (`.live.cfg`) and a refinement check (an `MC` wrapper with a witness on the shadow) | `ls my-system/*.cfg` |
| 4 | The liveness property fails with the fairness removed, in a committed cfg that expects it to fail | a cfg with `@expect: property <Name>` and no fairness in its `SPECIFICATION` |
| 5 | Every property in `PROPERTIES.md` kills at least one hand mutant, and each mutant is a folder with a one-line `WHAT.md` | `./tla check my-system/hand-mutants/<M>/<file>.cfg` reports the violation you expected, and a diff of each mutant folder against `my-system/` shows only the mutated module differs (the loop in the brief, under Properties) |
| 6 | `DECISIONS.md` names every abstraction and every bound, and has a symmetry argument (or says why none applies) | Read it next to every `CONSTANTS` line in your cfgs |
| 7 | `CONTRACT.md` has every section of the template, and a TraceSpec has accepted at least one real log | `./tla validate --log <file> --spec my-system/<Module>Trace.cfg` |
| 8 | `MEMO.md` fits on one page and answers the three handoff questions | Read it aloud. Over about 600 words is too long. |
| 9 | Your own-system files live in a private repository | The course repository's `.gitignore` keeps `my-system/` out of it; check where you pushed it |

Missing a must-have is not a low score. It is unfinished work: go back and finish it, then score.

## Part 2: The six durable skills

Each skill scores 0 to 3. The levels build on each other: a 3 includes everything in the 2.

### intent: stating intent as properties

| Score | What your files show |
|---|---|
| 0 | Only `TypeOK`, or properties that restate the spec's guards. |
| 1 | Properties exist, but some name actions (`Apply` happened) or mechanisms (the dedup table holds `e`) instead of what the owner wants. |
| 2 | Every owner's sentence in `PROPERTIES.md` has a formula over variables only, of the right kind (invariant, action property, liveness). Each one has failed on a mutant. |
| 3 | The promise also stands alone as an abstract spec with no mechanism in it, and your design refines it. `PROPERTIES.md` lists the requirements you could not state and says why. |

Test yourself: rewrite one action of your spec in a different but equivalent way. Do your properties still mean the same thing? If one breaks, it was about the mechanism.

### abstraction: choosing the abstraction

| Score | What your files show |
|---|---|
| 0 | The spec mirrors the code, function by function, or nothing says what was left out. |
| 1 | Some abstractions are listed, but not what bug each could hide. |
| 2 | `DECISIONS.md` lists every abstraction with the bug it could hide. Interchangeable things are model values. Each atomic action names the real mechanism that makes it atomic (one transaction, one lock, one write). |
| 3 | The refinement to your promise passes with its shadow witness reached, and you can name one detail you removed on purpose and the check that shows the removal changed nothing you claim. |

Test yourself: pick your largest action. What does the code do between its first and last effect, and who can observe that moment?

### hostile-env: modelling a hostile environment

| Score | What your files show |
|---|---|
| 0 | The network delivers everything once, in order, and nothing crashes. |
| 1 | Some faults are modelled, but the choice is not explained. |
| 2 | Each channel is a set, a bag or a queue, with a reason. Each component with state either crashes in the model or appears in `DECISIONS.md` as an exclusion, with the bug the exclusion could hide. Fairness sits only on actions your system performs, each with its real mechanism. |
| 3 | After the handoff you went back to the exclusions, and the memo names the fault the implementation is most likely to meet that the model still leaves out. |

Test yourself: which of your components keeps state in memory only? What happens to the properties if it restarts between any two steps?

### evidence: knowing what a piece of evidence covers

| Score | What your files show |
|---|---|
| 0 | "It works", "verified", "TLC proved it". |
| 1 | Checks pass, but some have no witness, or a witness a broken spec could reach. |
| 2 | Every passing cfg has witnesses that need real work and full coverage. `DECISIONS.md` has one claim sentence per cfg (property, model, constants, reductions, fairness, witnesses, what was not checked) and a "What is not verified" list. |
| 3 | Each fairness conjunct has been weakened or removed once and the failure read. Bounds come with a small-scope argument, not "it was fast". Symmetry is used only where the argument holds, and never with liveness. |

Test yourself: hand your claim sentence to someone who has not seen the spec. Can they tell what would make it false?

### counterexamples: reading counterexamples

| Score | What your files show |
|---|---|
| 0 | Failures were fixed by changing things until TLC went quiet. |
| 1 | Failures were fixed, but nothing records what each one was. |
| 2 | `DECISIONS.md` lists every failure you met and says whether it was the design, the mapping or the intent. The memo explains at least one counterexample in the system's own words. |
| 3 | You read a rejected log to its first divergence and explained it in terms of the code. You describe traces only in ways that hold for every counterexample TLC could have reported (who moved first is TLC's tie-break, not a fact, and a liveness lasso need not be the shortest one). |

Test yourself: take your favourite counterexample. Which step is the first one you would call a mistake, and why that one and not the one before it?

### acceptance: writing acceptance criteria an implementer cannot game

| Score | What your files show |
|---|---|
| 0 | No contract, or a contract in prose only. |
| 1 | `CONTRACT.md` exists but has no logging plan, or no commands that decide acceptance. |
| 2 | Every section of the template is there: owners, an interface whose guards are formulas, properties, environment assumptions, a logging plan, acceptance commands, out of scope. The files an implementer may not touch are named, and an acceptance command checks that they are unchanged. The acceptance section takes the logs from your own runs of the build, not the implementer's choice, and at least one log from your own run of an implementation (yours or someone else's) has been validated. The worked example's canned logs are practice and do not count here. |
| 3 | You did the handoff, found where the build drifts from the contract, said what the spec caught and what it could not, and tightened the contract. A committed check shows the tightened contract rejects the drift. |

Test yourself: you are the implementer, and you want green checks by Friday without doing the hard part. Which file would you change, and does your contract stop you?

## Part 3: Score it

Copy this table into `my-system/MEMO.md` or a file of its own.

| Skill | Score (0 to 3) | The evidence: a file, a line, or a command |
|---|---|---|
| intent | | |
| abstraction | | |
| hostile-env | | |
| evidence | | |
| counterexamples | | |
| acceptance | | |

**Done** means every must-have holds and no skill scores below 2. There is no pass mark on the total; it is there so you can watch it move.

Three habits make the score worth having:

- **Predict first.** Before you fill in the table, write down the total you expect. The gap between the prediction and the table is your calibration on your own work, the same measure the course shows for predictions.
- **Let a day pass.** Score the next day, from the files. Yesterday you knew what you meant; today you can only read what you wrote.
- **Lend out the memo.** Give `MEMO.md`, and nothing else, to a colleague you trust and may share it with, and ask what they now believe about the system. If their answer differs from your claim, the memo scores lower than you thought, whatever the rest shows.
