---
chapter: 06
title: Concurrency is interleaving
part: II
skills: [hostile-env, counterexamples]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06 · Concurrency is interleaving

An airline books seats with two lines of code: check that a seat is free, then book it. Argue in writing that this is safe with one seat left and two customers. Then run it.

This chapter models concurrent code the way TLC sees it: as every possible interleaving of the processes' steps. You write program counters by hand, decide how big each step is, build a mutual exclusion algorithm from three attempts that fail, and learn what TLC's deadlock report does and does not mean. By the end you can translate a small piece of concurrent code into a spec, and say exactly which atomicity it assumes.

## Before you start

- Chapters 03 to 05: cfgs, invariants, witnesses, coverage, functions, `EXCEPT`, `\E` and model values.
- On the essentials track, which skips chapter 05: read the recaps of 05-01, 05-02 and 05-05 in `chapters/05-just-enough-set-theory/CONCEPTS.md` first. This chapter's specs use model values, `Cardinality`, function sets `[S -> T]` and the `|->` constructor from the first lesson on.
- A working `./tla doctor` (see `START.md`).
- Time: the chapter page shows the estimate, generated from the lessons.

## Lessons

All five lessons are on the essentials track.

| ID | Lesson | What you do |
|---|---|---|
| 06-01 | Productive failure | Argue a check-then-act booking is safe; read TLC's overbooking |
| 06-02 | Program counters by hand | Translate a worker loop into labels, `pc` and actions |
| 06-03 | Atomicity is a choice | Watch coarser steps hide a lost update |
| 06-04 | Mutual exclusion | Three attempts that fail, then Peterson's algorithm by hand |
| 06-05 | Deadlock as TLC reports it | Tell a finished run from a jammed one |

Each lesson has a Warm-up and a Core exercise in `exercises/`; 06-02 adds a Stretch, a job queue from a blank page. `exercises/mx-names-stick/` (`06-mx`) mixes in earlier material.

## What else is here

- `specs/`: `SeatReserve`, `TaskBoard` (the course's running system), `BankTransfer` and `CoarseBankTransfer`, the mutex attempts `NaiveMutex`, `FlagMutex`, `TurnMutex` and `PetersonByHand`, and `LockedTransfer` with the variants the lessons run.
- `review/` (`06-review`): a teammate's deploy-slot mutex that passes only because deadlock checking is off.
- `ai/1-lock-too-small/` (`06-ai1`): an agent's fix for the overbooking that adds a lock, with a message saying the race is gone.
- `ai/2-compare-and-set/` (`06-ai2`): an agent's lock-free booking with an atomic `compareAndSet`. Decide, with evidence, whether its claim holds.
- `gate/` (`06-gate`): two ticket sellers and a lock; `gate/twin/` (`06-gate-twin`): two warehouse pickers. The skeletons supply the interface; you write everything else.

## Run it

From the repository root:

```sh
./tla check 06-01
./tla check 06-review
./tla check --gate 06
```

## Skills

`hostile-env` (modelling a hostile environment, here a scheduler that picks the worst order) and `counterexamples` (reading them).

## Elsewhere

- Web version: https://indicogni.com/learn/tla-plus/06-concurrency-is-interleaving/
- Recaps: `CONCEPTS.md`. Hints and explanation checks: `HINTS.md`. Predictions without answers: `PREDICT.md`.
- Solutions: `solutions/chapters/06-concurrency-is-interleaving/`, including the gate references and their mutants.
- Further reading: Gary L. Peterson, "Myths About the Mutual Exclusion Problem", *Information Processing Letters* 12(3), 1981. The models, names and constants here are the course's own.
