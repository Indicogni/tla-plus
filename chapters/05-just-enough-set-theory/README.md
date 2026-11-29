---
chapter: 05
title: Just enough set theory
part: II
skills: [abstraction, intent]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05 · Just enough set theory

A box office double-books a seat. The teammate who modelled it stored the sales as a set of `<<seat, guest>>` pairs, and wrote a guard that looked right. TLC finds the double booking in a trace you can read at a glance. What should the seats have been?

This chapter teaches the data side of TLA+, one failure at a time: sets and quantifiers as queries, functions as total maps, records, sequences and `SUBSET`, `CHOOSE` and recursion, and the constants and model values a cfg supplies. Each piece arrives because a model went wrong without it, and a TLC run shows the difference.

## Before you start

- Chapter 03 (TLC, invariants, witnesses, coverage, `TypeOK`) and chapter 04 (the shape of a spec).
- High-school algebra. Set notation is taught from zero, with every operator's spoken reading.
- Time: the chapter page shows the estimate, generated from the lessons.

## Lessons

These lessons are on the core track.

| ID | Lesson | What you do |
|---|---|---|
| 05-01 | Sets and quantifiers as queries | Find the double booking; write "is the seat taken?" as a query |
| 05-02 | Functions are total maps | Count `[S -> T]`, then count what TLC reaches; use `EXCEPT` |
| 05-03 | Records, sequences, SUBSET | A sharing bug hidden in a subset; a log of records |
| 05-04 | CHOOSE is deterministic | A model that passes every check because `CHOOSE` picked one value; recursion |
| 05-05 | Constants and model values | A 0 in a chart of guests, a cfg that aliases two constants, and `ASSUME` |

Each lesson has a Warm-up and a Core exercise in `exercises/`. 05-03 adds a Stretch, a boarding queue. `exercises/mx-key-cabinet/` (`05-mx`) mixes this chapter with earlier ones.

## What else is here

- `specs/`: `SeatBooking`, `SeatChart`, `Permissions`, `InventoryLedger`, and the small variants each lesson runs.
- `review/` (`05-review`): a teammate's quorum commit that passes on their cfg.
- `ai/1-in-vs-subseteq/` (`05-ai1`): a feature-flag service and a message that says its refusal works, curated in the style of assistant output.
- `gate/` (`05-gate`): meeting-room booking; `gate/twin/` (`05-gate-twin`): library loans. The skeletons supply the interface, and you write everything else.

## Run it

From the repository root:

```sh
./tla check 05-01
./tla check 05-review
./tla check --gate 05
```

## Skills

`abstraction` (choosing the abstraction), `intent` (stating intent as properties).

## Elsewhere

- Web version: https://indicogni.com/learn/tla-plus/05-just-enough-set-theory/
- Read the lessons rendered, on the web page. In the repository their numbers and output blocks are placeholders that `./tla` fills in.
- Recaps: `CONCEPTS.md`. Hints and explanation checks: `HINTS.md`. Predictions without answers: `PREDICT.md`.
- Solutions: `solutions/chapters/05-just-enough-set-theory/`, including the gate references and their mutants.
- Further reading: the set theory TLA+ uses, and the standard modules `FiniteSets` and `Sequences`, are defined in *Specifying Systems*, free from [Lamport's TLA+ site](https://lamport.azurewebsites.net/tla/book.html).
