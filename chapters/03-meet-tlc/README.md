---
chapter: 03
title: Meet TLC
part: I
skills: [intent, counterexamples, evidence]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03 · Meet TLC

Kitchen Measures. You have a 3-cup jug, a 7-cup jug, a tap and a sink, and no markings on either jug. A recipe needs exactly 5 cups. Can you measure it, and how many moves does the shortest recipe take?

Here you write the puzzle in TLA+, let the model checker TLC search every state it can reach, and learn to read what TLC tells you and what it does not. A green result can mean "no state in this model breaks your claim" or "your model never got anywhere"; lesson 03-03 shows how to tell them apart.

The goals: run SANY and TLC with one command, write a `.cfg`, get counterexamples from invariants, read TLC's numbers, follow the witness rule, write `TypeOK`, and catch the checks you forgot to configure.

## Before you start

- Chapters 01 and 02: states, steps, behaviors, and actions as formulas. <!-- lint-allow: number reason=chapter numbers, not counts -->
- A working `./tla doctor` (see `START.md`).
- Time: the chapter page shows the estimate, generated from the lessons.

## Lessons

All five lessons are on the essentials track.

| ID | Lesson | What you do |
|---|---|---|
| 03-01 | One command | SANY, the cfg, TLC, `ASSUME` |
| 03-02 | Your first counterexample | Claim "never five cups"; read the recipe |
| 03-03 | Break it on purpose | Vacuous passes, witnesses and coverage |
| 03-04 | Reading the numbers | Distinct, generated, depth; states versus steps |
| 03-05 | TypeOK, and the check you didn't configure | `TypeOK`, missing invariants, deadlock, debugging aids; milestone 2 |

Each lesson has a Warm-up and a Core exercise in `exercises/`; 03-05 adds a Stretch, a microwave oven.

## What else is here

- `specs/`: `KitchenMeasures`, `Thermostat`, and the variants the lessons run.
- `review/` (`03-review`): a teammate's ice maker, and a cfg change that hides a bug.
- `ai/1-type-only-safety/` (`03-ai1`): an AI-written lift spec whose only invariant is `TypeOK`, and a message claiming safety.
- `ai/2-correct-thermostat/` (`03-ai2`): an AI-written heat pump. Decide, with evidence, whether its claim holds.
- `gate/` (`03-gate`): a vending machine's coin box; `gate/twin/` (`03-gate-twin`): a parking meter. The skeletons supply the variables, `TypeOK` and the action names.

## Run it

From the repository root:

```sh
./tla check 03-01
./tla check 03-review
./tla check --gate 03
```

## Skills

`intent` (stating intent as properties), `counterexamples` (reading them), `evidence` (knowing what a check covers).

## Elsewhere

- Web version: https://indicogni.com/learn/tla-plus/03-meet-tlc/
- Recaps: `CONCEPTS.md`. Hints and explanation checks: `HINTS.md`. Predictions without answers: `PREDICT.md`.
- Solutions: `solutions/chapters/03-meet-tlc/`, including the gate references and their mutants.
- Further reading: measuring with unmarked vessels is among the puzzles in Claude-Gaspard Bachet's *Problèmes plaisants et délectables qui se font par les nombres*, a collection first published in the seventeenth century and reprinted many times. The MacTutor essay on Bachet (https://mathshistory.st-andrews.ac.uk/Strick/bachet.pdf) lists it as "Transferring liquids". This version, its names and its constants are the course's own. The best-known TLA+ version of the puzzle is the "Die Hard" lecture of Lamport's [TLA+ Video Course](https://lamport.azurewebsites.net/video/videos.html), with other jug sizes and another goal; watch it after this chapter, because it walks through the same search.
