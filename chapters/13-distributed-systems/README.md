---
chapter: 13
title: Distributed systems, honestly
part: V
skills: [hostile-env, intent, evidence]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13 · Distributed systems, honestly

Two-phase commit is "solved". So where does it block? This chapter specifies real protocols with their failures switched on: coordinators that crash, votes that never arrive, clocks that run slow, leaders that have been replaced and do not know it. Each lesson checks the safety a protocol can keep, and names the assumption its liveness rests on.

The goals: specify protocols with failures included; separate the safety you check from the liveness you can only argue for; model time without clocks; and check one industrial-shaped spec, a cut-down Raft log.

## Before you start

- Chapter 08 (messages in a set), chapters 09 and 10 (liveness and fairness), and chapter 12 (what a bounded check covers).
- A working `./tla doctor` (see `START.md`).
- Time: the chapter page shows the estimate, generated from the lessons.

## Lessons

All five lessons are on the core track.

| ID | Lesson | What you do |
|---|---|---|
| 13-01 | 2PC and the coordinator crash | Find where two-phase commit blocks; safety versus liveness |
| 13-02 | Agree on one value | Single-decree agreement: why overlapping majorities are not enough |
| 13-03 | Leader election, simplified | `AtMostOneLeader` fails; `AtMostOneLeaderPerTerm` holds |
| 13-04 | Leases without wall clocks | Time as bounded countdowns; the margin that covers drift |
| 13-05 | Raft-lite log replication | `LogMatching`, `StateMachineSafety`, and what small bounds can show |

Each lesson has a Warm-up and a Core exercise in `exercises/`. 13-05 adds a Stretch, and `exercises/mx-lease-starvation/` is the chapter's Mixed item.

## What else is here

- `specs/`: `TwoPhaseCommit`, `SingleDecree`, `LeaderElection`, `LeaseLock` and `RaftLite`, plus the broken variants the lessons run.
- `review/` (`13-review`): a teammate's stock reservation, which lets a warehouse give up after it voted yes.
- `ai/1-two-leaders/` (`13-ai1`): an agent's "refactor" of `LeaderElection` that lets one server vote twice in a term.
- `ai/2-correct-lease/` (`13-ai2`): an AI-written lease with renewal. Decide, with evidence, whether its claim holds.
- `gate/` (`13-gate`): a leader lease with crashes; `gate/twin/` (`13-gate-twin`): shard ownership. The skeletons supply the interface only; you write the cfg too.

## Run it

From the repository root:

```sh
./tla check 13-01
./tla check 13-review
./tla check --gate 13
```

## Skills

`hostile-env` (modelling a hostile environment), `intent` (stating intent as properties), `evidence` (knowing what a check covers).

## Elsewhere

- Web version: https://indicogni.com/learn/tla-plus/13-distributed-systems/
- Recaps: `CONCEPTS.md`. Hints and explanation checks: `HINTS.md`. Predictions without answers: `PREDICT.md`.
- Solutions: `solutions/chapters/13-distributed-systems/`, including the gate references and their mutants.
- Further reading: Jim Gray's *Notes on Data Base Operating Systems* (1978) for two-phase commit, Leslie Lamport's [*Paxos Made Simple*](https://lamport.azurewebsites.net/pubs/pubs.html#paxos-simple) (2001) for agreement, and Diego Ongaro and John Ousterhout's [Raft paper](https://raft.github.io/raft.pdf) (2014). The specs here, their names and their constants are the course's own.
