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

The goals: derive `WF` from a starvation trace; read `ENABLED` and "continuously" precisely; derive `SF` from an action that keeps flickering on and off; see why fairness can hide liveness bugs but never safety bugs; name where real fairness comes from; and write fairness in PlusCal.

## Before you start

- Chapter 09: liveness, `~>`, lassos, and the `.live.cfg` split.
- Chapters 04 and 06: `<<A>>_v`, and processes that interleave.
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

- `specs/`: `FairLock`, `Elevator`, `DiningPhilosophers` (with a left-handed philosopher), `TaskBoard` in TLA+ and in PlusCal, and the one-change variants the lessons run.
- `review/` (`10-review`): a teammate's mail relay, where one quantifier sits in the wrong place.
- `ai/1-wf-not-sf/` (`10-ai1`): a single-track railway, and an assistant's account of its fairness.
- `ai/2-sf-everywhere/` (`10-ai2`): a two-priority scheduler, and an assistant's claim that nothing starves.
- `ai/3-correct-fair-lock/` (`10-ai3`): a queue lock. Decide, with evidence, whether its claim holds.
- `gate/` (`10-gate`): round-robin printer arbitration, with a printer that goes offline between jobs; `gate/twin/` (`10-gate-twin`): a shared charging station whose power can be cut. The skeletons supply the interface only.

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
- Further reading: the dining philosophers problem goes back to Edsger W. Dijkstra's 1971 paper *Hierarchical ordering of sequential processes*. This table, its left-handed philosopher and its names are the course's own. Two flags and a turn (`10-mx`) is Gary L. Peterson's 1981 mutual-exclusion algorithm (*Myths About the Mutual Exclusion Problem*, Information Processing Letters 12(3)); this model and its names are the course's own.
