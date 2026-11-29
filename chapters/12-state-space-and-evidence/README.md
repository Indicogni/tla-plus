---
chapter: 12
title: Taming the state space, choosing your evidence
part: IV
skills: [evidence, abstraction]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- lint-allow: number reason=the chapter number in the title, not a count -->
# 12 · Taming the state space, choosing your evidence

Two-phase commit with two, three and four participants. Predict how many states each model has before you run it. Then the harder question: TLC checked three participants, and your cluster has five. What do you know?

This chapter opens TLC up, teaches the tools that make an enormous or infinite model checkable and the price each one charges, and shows how to word a claim a sceptical teammate can check. Then it goes past model checking: inductive invariants, Apalache and TLAPS.

## Before you start

- Chapters 09 to 11: liveness, fairness and refinement. The liveness checks here assume you can read a lasso.
- Chapter 03, lesson 04: what distinct, generated and depth mean.
- Time: the chapter page shows the estimate, generated from the lessons.

## Lessons

| ID | Lesson | What you do |
|---|---|---|
| 12-01 | Inside TLC | Breadth-first search, fingerprints, why liveness costs more |
| 12-02 | Predict the growth curve | `TwoPhaseCommit` at three sizes; `CONSTRAINT`, `ACTION_CONSTRAINT`, `VIEW` |
| 12-03 | Symmetry and its traps | A symmetry that pays, one that hides a bug, one that breaks liveness |
| 12-04 | Simulation and honest claims | `-simulate`, the small-scope hypothesis, the claim sentence; milestone 6 |
| 12-05 | Reachable versus inductive | The one-step check; strengthening an invariant |
| 12-06 | Choosing your evidence | The evidence table; a TLAPS proof and Apalache annotations, read as source |

Each lesson has a Warm-up and a Core exercise in `exercises/`. 12-05 adds a Stretch, `TwoPhaseCommit` by induction, and `exercises/mx-charged-twice/` is a mixed item.

## What else is here

- `specs/`: the models the lessons run, with inputs for the optional tools in `proofs/` (TLAPS) and `apalache/`. The course shows those inputs and never their output.
- `review/` (`12-review`): a teammate's commit timer, and a bound that was not free.
- `ai/1-faster-and-wrong/` (`12-ai1`): an assistant's speed-up that makes a known bug disappear.
- `gate/` (`12-gate`): a lock service TLC cannot finish; `gate/twin/` (`12-gate-twin`): a primary handoff. Each asks for sound reductions, a claim, and an inductive invariant.

## Run it

From the repository root:

```sh
./tla check 12-01
./tla check 12-review
./tla check --gate 12
```

## Skills

`evidence` (knowing what a piece of evidence covers), `abstraction` (choosing what a model leaves out).

## Elsewhere

- Web version: https://indicogni.com/learn/tla-plus/12-state-space-and-evidence/
- Recaps: `CONCEPTS.md`. Hints and explanation checks: `HINTS.md`. Predictions without answers: `PREDICT.md`.
- Solutions: `solutions/chapters/12-state-space-and-evidence/`, including the gate references and their mutants.
- Further reading and sources (Lamport's hour clock, Jim Gray's two-phase commit, Peterson's algorithm): `CONCEPTS.md`. These versions, their names and their constants are the course's own.
