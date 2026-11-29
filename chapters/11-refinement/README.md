---
chapter: 11
title: Refinement is implication
part: IV
skills: [abstraction, intent]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11 · Refinement is implication

Your key-value store takes three messages to do a write: a put to the primary, a sync to the backup, an ack to the client. Your product manager describes it in one line: "a write replaces a key's value". Is the three-message protocol the same thing as that line? Not similar, not inspired by: the same thing, in every behavior the model allows, including the ones with crashes in awkward places. And in one direction: every behavior of the design is a behavior of the intent, not the other way round.

This chapter turns "the same thing" into a check TLC can run. You write the one-line intent as a spec, read the abstract state off the design with a mapping, and check that the design's spec implies the intent's. You break mappings on purpose and read the traces, see why stuttering, the odd subscript from chapter 04, is what makes any of this possible, and meet the case where no mapping exists until you add a variable that remembers. Chapter 08's alternating bit protocol finally gets the intent it was built for.

## Before you start

- Chapter 04 (stuttering and the shadow), chapter 08 (the alternating bit protocol) and chapter 10 (fairness).
- A working `./tla doctor` (see `START.md`).
- Time: the chapter page shows the estimate, generated from the lessons.

## Lessons

All five lessons are on the core track.

| ID | Lesson | What you do |
|---|---|---|
| 11-01 | One system, three granularities | Which questions each model can answer, and what each costs |
| 11-02 | The one-line intent | `AtomicKV`, and the first refinement check |
| 11-03 | Refinement mappings | A mapping is an expression; the alternating bit protocol refines a reliable channel's safety part |
| 11-04 | Break the mapping, read the trace | Reading refinement counterexamples; why a step-locked mapping fails, and how stuttering lets refinement work |
| 11-05 | When no mapping exists | A history variable, fairness under refinement, prophecy and `\EE`; milestone 5 |

Each lesson has a Warm-up and a Core exercise in `exercises/`. 11-03 adds a Stretch: the TaskBoard as a queue.

## What else is here

- `specs/`: `AtomicKV`, `ReplicatedKV`, `ReliableChannel`, `AlternatingBit`, `TaskBoard`, and the refinement checks the lessons run, broken ones included.
- `review/` (`11-review`): a teammate adds primary failover and checks everything except the refinement.
- `ai/1-wrong-variable/` (`11-ai1`): an AI-written mapping for a replicated counter that parses and reads the wrong variable.
- `ai/2-all-stutter/` (`11-ai2`): an AI-written mapping to a constant, with a passing check and a witness on the wrong side.
- `gate/` (`11-gate`): a write-back cache that must implement an atomic register, graded through your mapping. `gate/twin/` (`11-gate-twin`): a two-phase file save that must implement an atomic file.

## Run it

From the repository root:

```sh
./tla check 11-02
./tla check 11-review
./tla check --gate 11
```

## Skills

`abstraction` (choosing the abstraction), `intent` (stating intent as properties).

## Elsewhere

- Web version: https://indicogni.com/learn/tla-plus/11-refinement/
- Recaps: `CONCEPTS.md`. Hints and explanation checks: `HINTS.md`. Predictions without answers: `PREDICT.md`.
- Solutions: `solutions/chapters/11-refinement/`, including the gate references and their mutants.
- Further reading: Martín Abadi and Leslie Lamport, "The Existence of Refinement Mappings" (1991), and Leslie Lamport and Stephan Merz, "Auxiliary Variables in TLA+" (2017). The specs and examples here are the course's own.
