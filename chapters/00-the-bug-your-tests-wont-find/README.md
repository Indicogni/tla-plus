---
chapter: 00
title: The bug your tests won't find
part: I
skills: [counterexamples, evidence]
gate: false
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 00 · The bug your tests won't find

Two transfers run at the same time on one account. The function that moves the money is a few lines of Python, and its 200 tests all pass. Which final balances are possible?

This chapter answers that question three ways. First you predict. Then you see every order in which the two transfers' steps can happen, laid out as a tree. Then you run the model checker TLC on a short model of the same code and read the counterexample it prints. Along the way you learn how the rest of the course works: the lesson loop, hints and notes, gates, and how to use AI tools inside it.

The goals: feel that concurrency bugs live in interleavings, get a first TLC counterexample in lesson 00-03, and learn how the course works. There is no TLA+ to write yet: chapter 01 builds the ideas without syntax, and chapter 02 starts the language.

## Before you start

- Terminal and Git. Reading a short Python function. Python itself is optional.
- Java 21 and the pinned TLA+ tools, or a Codespace. `START.md` in the repository root covers both, and lesson 00-03 runs `./tla doctor` to check your setup.
- Time: the chapter page shows the estimate, generated from each lesson's own `minutes` field.

## Lessons

All four lessons are on the essentials track. The labs, and the numbers TLC produced, appear on the web version (see Elsewhere); the files under `lessons/` hold only the directives that produce them.

| ID | Lesson | What you do |
|---|---|---|
| 00-01 | Predict the balance | Commit to the possible final balances, then check them against every interleaving |
| 00-02 | Every interleaving | Count the interleavings, find the bad ones and the three-step window |
| 00-03 | Your first TLC run | Run `./tla doctor` and your first `./tla check`, and read the trace |
| 00-04 | How this course works | The loop, calibration, hints, the AI-use policy, and keeping your own work private |

## What else is here

- `specs/Transfer.tla`: the model, complete and ready to run. `Transfer.cfg` checks the invariant `NoFreeMoney` and expects it to fail. `Transfer.explore.cfg` explores every state for the interleavings lab. `Transfer.equal.cfg` is the 00-03 Core practice.
- `impl/py/`: the Python `transfer()` and its tests (`python3 -m unittest` in that folder).
- `ai/1-agent-transfer/` (`00-ai1`): an agent's `transfer()` with a passing test suite and a confident message. Predict whether it is correct, then let TLC decide. It is the Core practice of 00-04.
- No gate in this chapter. Gates start in chapter 03.

## Run it

From the repository root:

```sh
./tla doctor
./tla check 00-03
./tla check 00-ai1
```

## Skills

Reading counterexamples (`counterexamples`), and knowing what a piece of evidence covers (`evidence`).

## Elsewhere

- Web version: https://indicogni.com/learn/tla-plus/00-the-bug-your-tests-wont-find/
- Recap of each lesson: `CONCEPTS.md`. Hints and explanation checks: `HINTS.md`.
- Answers to every prediction: `solutions/chapters/00-the-bug-your-tests-wont-find/PREDICT-ANSWERS.md`. The fix for `00-ai1`: `solutions/chapters/00-the-bug-your-tests-wont-find/ai/1-agent-transfer/`.
