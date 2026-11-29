---
chapter: 02
title: Actions are formulas
part: I
skills: [intent]
gate: false
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 02 · Actions are formulas

Is `x' = x + 1` an assignment? Commit to an answer before you read on.

In chapter 01 you described systems with tables of guards and updates. Here you write them in TLA+, and the first thing to unlearn is the equals sign. An action is not a command that changes a variable. It is a formula that is true or false of a pair of states, an old one and a new one. Everything in this chapter follows from taking that literally: what an action says about a variable it never mentions, what `\/` means in a step, and why TLC sometimes refuses a formula that is perfectly good mathematics.

The goals: read primed variables as the next state; write the frame with `UNCHANGED`; read disjunction as nondeterminism; and read `/\`, `\/`, `=>`, `\E` and `\A` as filters.

## Before you start

- Chapter 01: states, steps, behaviors, and the state-graph builder.
- A working `./tla doctor` (see `START.md`).
- Time: the chapter page shows the estimate, generated from the lessons.

TLC runs in this chapter, but you only read its verdicts and errors. Every exercise comes with its cfg; writing cfgs is chapter 03.

## Lessons

All four lessons are on the essentials track.

| ID | Lesson | What you do |
|---|---|---|
| 02-01 | Primes | An action relates two states; why TLC wants the prime on the left |
| 02-02 | UNCHANGED and the frame | What an action allows for a variable it forgets, and TLC's refusal |
| 02-03 | Or means "may" | Nondeterminism; the TLA+ twin of `TrafficLight` and a variant of `DialLock` |
| 02-04 | Just enough logic | Connectives and quantifiers as filters; conjunct order in TLC |

Each lesson has a Warm-up and a Core exercise in `exercises/`; 02-04 adds a Stretch, a car park written from prose.

## What else is here

- `specs/`: `HourClock`, `AlarmClock`, `TrafficLight`, `DialLock`, and the small variants the lessons run beside them, some that pass and some that fail.
- `review/` (`02-review`): a teammate's junction lights. Every check passes; find the bad edge in the state graph.
- `ai/1-spot-the-hallucination/` (`02-ai1`): eight snippets written in the style of AI output (provenance: curated). Six are flawed in ways SANY or TLC catch; two are correct and look suspicious.

There is no gate in this chapter. Gates start in chapter 03.

## Run it

From the repository root:

```sh
./tla check 02-01
./tla check 02-review
./tla check 02-ai1
```

## Skills

`intent` (stating intent as formulas: actions now, properties from chapter 03).

## Elsewhere

- Web version: https://indicogni.com/learn/tla-plus/02-actions-are-formulas/
- Recaps: `CONCEPTS.md`. Hints and explanation checks: `HINTS.md`. Predictions without answers: `PREDICT.md`.
- Solutions: `solutions/chapters/02-actions-are-formulas/`, including the review's fix and the AI item's answer.
