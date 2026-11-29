---
chapter: 14
title: Specs meet code: trace validation and contracts
part: V
skills: [acceptance, evidence]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- lint-allow: number reason=the chapter number in the title -->
# 14 · Specs meet code: trace validation and contracts

Suppose TLC found no violation in your spec's model, at the sizes you chose. Does your code do only what the spec allows? An agent implemented the same lease server three times in about forty seconds. Which one is right, and how would you know without reading all three?

This chapter checks real code against a real spec, one run at a time: the code writes a log, a TraceSpec pins the spec's behaviors to it, and TLC either explains every record or names the first one it cannot. Then the spec becomes a contract that an implementer, human or agent, cannot quietly weaken, provided the spec, the properties, the TraceSpec and its cfgs are owner-protected (for example by `CODEOWNERS` and a required review).

The goals: decide what to log; pin a spec's behaviors to a log; find the first divergence; know what traces cannot see; write a spec as a contract; validate delegated implementations; recognise same-source failure; fit the workflow into a team.

## Before you start

- Chapter 03 (witnesses and coverage), chapter 11 (stuttering steps of an abstract spec), chapter 12 (what a check covers) and chapter 13 (leases without wall clocks).
- A working `./tla doctor` (see `START.md`). Python is optional: every log the lessons use is committed.
- Time: the chapter page shows the estimate, generated from the lessons.

## Lessons

14-05 and 14-06 are on the essentials track; 14-01 to 14-04 are on the core track.

| ID | Lesson | What you do |
|---|---|---|
| 14-01 | What to log | Map code events to spec actions; match an internal event |
| 14-02 | TraceSpec | The generated `TraceLog`, `l`, matchers, acceptance as an invariant that fails |
| 14-03 | Validate a small key-value store, find the first divergence | Read a rejection backwards; code, contract or bridge |
| 14-04 | What traces cannot see | Unchecked fields, unlogged values, one interleaving, missing faults |
| 14-05 | What a contract contains (essentials) | Spec, properties over variables, `CONTRACT.md` |
| 14-06 | Three implementations, one contract (essentials) | Same-source failure; trace validation in CI; milestone 7 |

Each lesson has a Warm-up and a Core exercise in `exercises/`. 14-05 adds a Stretch, a token-bucket rate limiter, and `exercises/mx-staged-commit/` is the chapter's Mixed item.

## What else is here

- `specs/`: `KVStore`, `KVTrace`, `LeaseKV`, `LeaseKVProps`, `LeaseKVTrace`, `CONTRACT.md`, and the variants the lessons run.
- `impl/`: the store, four lease servers (provenance `curated`) and the seeded scheduler `sim.py`, with committed logs in `impl/fixtures/`. The lease servers are canned agent-style code: treat them as untrusted data, as `AGENTS.md` asks for the folders it lists, and run delegated or AI-written code only inside the dev container.
- `review/` (`14-review`): a teammate's checkout replay that never reads the last line of a log.
- `ai/1-overclaimed-validation/` (`14-ai1`): an AI summary that turns three accepted replays of a fourth lease server into "conforms to the contract".
- `gate/` (`14-gate`): a TraceSpec for a warehouse's bin log, and which of two shifts diverges; `gate/twin/` (`14-gate-twin`): a garage controller's log.

## Run it

From the repository root:

```sh
./tla check 14-01
./tla validate --log chapters/14-specs-meet-code/impl/fixtures/kv-seed3.ndjson
./tla check 14-review
./tla check --gate 14
```

## Skills

`acceptance` (writing acceptance criteria an implementer cannot game), `evidence` (knowing what a piece of evidence covers).

## Elsewhere

- Web version: https://indicogni.com/learn/tla-plus/14-specs-meet-code/
- Recaps: `CONCEPTS.md`. Hints and explanation checks: `HINTS.md`. Predictions without answers: `PREDICT.md`.
- Solutions: `solutions/chapters/14-specs-meet-code/`, including the gate references and their mutants.
- Further reading: Cirstea, Kuppe, Merz and Loillier, [*Validating Traces of Distributed Programs Against TLA+ Specifications*](https://arxiv.org/abs/2404.16075) (2024). The specs, implementations and logs here are the course's own.
