---
chapter: 07
title: PlusCal: labels are atomicity
part: II
skills: [abstraction, counterexamples]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07 · PlusCal: labels are atomicity

The same algorithm, with labels in three places. Two ticket sellers, one seat left. Which version can sell the seat twice?

PlusCal is a small language of processes and assignments that a translator turns into TLA+. It writes the program counter, the frame and `Next` for you, so you can model the code you have without the bookkeeping of chapter 06. It adds no new meaning: every construct translates into formulas you already read. The one thing it asks of you is the one thing that matters in concurrent code: where a process can be interrupted. That is what a label says.

The goals: read a translation, and know what each line of it came from; place labels where the real system can be interrupted, and predict what moving one does; use processes, `await`, `either` and `with`; and model a bounded producer and consumer.

## Before you start

- Chapter 06: program counters by hand, atomicity, mutual exclusion, and deadlock as TLC reports it.
- Chapter 03's witness rule and chapter 05's functions and sets.
- Time: the chapter page shows the estimate, generated from the lessons.

## Lessons

All five lessons are on the core track.

| ID | Lesson | What you do |
|---|---|---|
| 07-01 | Read the translation first | Your chapter 06 pc, generated; the `Terminating` disjunct |
| 07-02 | Labels are steps | One step from label to label; the translator's label rules |
| 07-03 | Processes, await, either, with | Four constructs, four familiar formulas; what coverage cannot see |
| 07-04 | Move a label, change the bugs | Three placements, one race; invariants between labels |
| 07-05 | Producer and consumer | `BoundedBuffer`; deadlock and errors in PlusCal |

Each lesson has a Warm-up and a Core exercise in `exercises/`; 07-05 adds a Stretch, readers and writers. `exercises/mx-type-the-translation/` (`07-mx`) is the chapter's mixed item.

## What else is here

- `specs/`: `BankTransferPlusCal` and its hand-written twin, `HitCounter`, `PetersonPlusCal`, `Courier`, the three `BoxOffice` placements, `BoundedBuffer`, and the variants the lessons run.
- `review/` (`07-review`): a teammate reorders a release pipeline's two writes, so that `latest` moves before the upload, and calls them independent.
- `ai/1-coarse-labels/` (`07-ai1`): an AI translates an English mutex description into PlusCal, and its labels are too coarse.
- `gate/` (`07-gate`): a bounded job pool with two workers; `gate/twin/` (`07-gate-twin`): a print spooler. The skeletons supply the interface; you write the algorithm, `TypeOK` and `Safety`.

## Run it

From the repository root:

```sh
./tla check 07-01
./tla check 07-review
./tla check --gate 07
```

`./tla check` translates PlusCal before every run and keeps the translation in each file up to date. Never edit the translation by hand.

## Skills

`abstraction` (choosing what is one step), `counterexamples` (reading them).

## Elsewhere

- Web version: https://indicogni.com/learn/tla-plus/07-pluscal/
- Recaps: `CONCEPTS.md`. Hints and explanation checks: `HINTS.md`. Predictions without answers: `PREDICT.md`.
- Solutions: `solutions/chapters/07-pluscal/`, including the gate references and their mutants.
- Peterson's algorithm is from G. L. Peterson, "Myths about the mutual exclusion problem", *Information Processing Letters* 12(3), 1981. PlusCal is described in L. Lamport, "The PlusCal Algorithm Language", ICTAC 2009, and in the PlusCal manual on Lamport's TLA+ site.
