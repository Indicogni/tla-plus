---
chapter: 10
title: Fairness, derived
part: III
skills: [hostile-env, intent, evidence]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10 · Fairness, derived

You are the scheduler, and you are hostile. Two processes share a lock. Starve process `B` for ever.

You will manage it, more than once. Each time you win, you find one cheat, and the course takes that cheat away with a single conjunct. Write the conjuncts down and you have weak fairness and strong fairness, derived from your own counterexamples instead of handed to you as definitions. Then the chapter turns round. Fairness is an assumption about the world, and an assumption that is too strong makes a broken design pass. So the last two lessons ask what fairness can hide, and what real mechanism, if any, keeps each promise.

## Before you start

- Chapter 09: liveness, `~>`, lassos, and the `.live.cfg` split.
- Chapters 04 and 06: `<<A>>_v`, and processes that interleave.
- On the essentials track: 10-05 writes fairness on PlusCal processes (`fair`, `fair+`) and reads their translation. Read the recaps of 04-03, 07-01 and 07-02 (`chapters/04-stuttering/CONCEPTS.md`, `chapters/07-pluscal/CONCEPTS.md`) before that lesson.
- Time: the chapter page shows the estimate, generated from the lessons.

## Lessons

All five lessons are on the essentials track.

| ID | Lesson | What you do |
|---|---|---|
| 10-01 | Be the scheduler | Starve a process by hand; the system never stops and it still starves |
| 10-02 | Weak fairness from a starvation trace | `ENABLED`, `<<A>>_v`, "continuously"; `WF` written by hand |
| 10-03 | When WF is not enough | Strong fairness; philosophers at a table |
| 10-04 | Fairness hides liveness bugs, never safety bugs | Strong fairness everywhere, and what it costs |
| 10-05 | Where fairness comes from | Schedulers, retries, timeouts, `Lose`; `fair` and `fair+`; milestone 4 |

Each lesson has a Warm-up and a Core exercise in `exercises/`; 10-05 adds a Stretch, a ticket lock. `exercises/mx-two-flags-and-a-turn/` (`10-mx`) mixes this chapter with earlier ones.

## What else is here

- `specs/`: `FairLock`, `Elevator`, `DiningPhilosophers`, `TaskBoard` in TLA+ and in PlusCal, and the one-change variants the lessons run.
- `review/` (`10-review`): a mail relay with one quantifier in the wrong place.
- `ai/` (`10-ai1` to `10-ai3`): a single-track railway, a two-priority scheduler and a queue lock, each with an assistant's claim to judge.
- `gate/` (`10-gate`): round-robin printer arbitration; `gate/twin/` (`10-gate-twin`): a shared charging station. The skeletons supply the interface only.

## Run it

From the repository root:

```sh
./tla check 10-01
./tla check 10-review
./tla check --gate 10
```

## Skills

`hostile-env` (modelling a hostile environment), `intent` (stating intent as properties), `evidence` (knowing what a check covers).

## Elsewhere

- Web version: https://indicogni.com/learn/tla-plus/10-fairness/
- Recaps: `CONCEPTS.md`. Hints and explanation checks: `HINTS.md`. Predictions without answers: `PREDICT.md`.
- Solutions: `solutions/chapters/10-fairness/`, including the gate references and their mutants.
- Further reading: the dining philosophers problem was first published in Edsger W. Dijkstra's 1971 paper *Hierarchical ordering of sequential processes*. Two flags and a turn (`10-mx`) is Gary L. Peterson's 1981 mutual-exclusion algorithm (*Myths About the Mutual Exclusion Problem*, Information Processing Letters 12(3)). Both models and their names are the course's own.
