---
chapter: 09
title: Eventually
part: III
skills: [intent, counterexamples]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09 · Eventually

Here is a finite log from a server: a request, then nothing. Can it show that the server will never respond?

It cannot, and the reason opens the second half of the course. Every invariant you have written so far says that something bad never happens, and a finite trace can show the bad thing. This chapter is about the other kind of claim: that something good eventually happens. No finite trace can refute that, so TLC shows you an infinite behavior instead, drawn as a lasso. And it turns out that a spec allows the system to do nothing at all, which is why "eventually" always needs an assumption.

The goals: safety and liveness, defined precisely; the operators `[]`, `<>`, `[]<>`, `<>[]` and `~>`; reading lasso counterexamples; `PROPERTY` and the separate liveness cfg; and three things that are easy to confuse: deadlock, termination and liveness.

## Before you start

- Chapters 03 and 04: TLC, invariants, and stuttering.
- Chapter 06 helps for the review and for one practice item.
- Time: the chapter page shows the estimate, generated from the lessons.

## Lessons

All five lessons are on the essentials track.

| ID | Lesson | What you do |
|---|---|---|
| 09-01 | The prefix judge | Safety and liveness, defined; a light that never turns green |
| 09-02 | Operators on lassos | `[]`, `<>`, `[]<>`, `<>[]`, `~>` on a lighthouse |
| 09-03 | Why TLC shows you a lasso | `PROPERTY`, the `.live.cfg` split, the initial-state trap |
| 09-04 | Doing nothing is legal | `<>Done` fails with a stutter; the fairness assumption |
| 09-05 | Deadlock, termination, liveness | Four buffers, four different stories |

Each lesson has a Warm-up and a Core exercise in `exercises/`; 09-05 adds a Stretch, a launch countdown. `exercises/mx-two-clerks-one-tally/` (`09-mx`) mixes this chapter with earlier ones.

## What else is here

- `specs/`: `TrafficLight`, `Lighthouse`, `Elevator`, `BoundedBuffer`, and the one-change variants the lessons run. Every spec but the lighthouse has a safety cfg and, where it matters, a `.live.cfg`; the lighthouse has one cfg per property, for the table in 09-02.
- `review/` (`09-review`): a teammate's nightly backup, with deadlock checking on and a reason it never fires.
- `ai/1-guarantees-progress/` (`09-ai1`): an AI-written dispatcher and a message claiming "this guarantees progress".
- `gate/` (`09-gate`): a three-floor dumbwaiter; `gate/twin/` (`09-gate-twin`): a ticket queue at a deli counter. You write the liveness property and the assumption it needs.

## Run it

From the repository root:

```sh
./tla check 09-01
./tla check 09-review
./tla check --gate 09
```

## Skills

`intent` (stating intent as properties), `counterexamples` (reading them).

## Elsewhere

- Web version: https://indicogni.com/learn/tla-plus/09-eventually/
- Recaps: `CONCEPTS.md`. Hints and explanation checks: `HINTS.md`. Predictions without answers: `PREDICT.md`.
- Solutions: `solutions/chapters/09-eventually/`, including the gate references and their mutants.
