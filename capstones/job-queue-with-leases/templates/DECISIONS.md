<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions about the job queue model

Fill this file in place. A reader should be able to tell from this file alone what TLC did and did not cover. Name every abstraction and every bound: mastery item 3 asks for exactly that.

## Abstractions

| What I left out or simplified | Why no requirement depends on it | What bug it could hide |
|---|---|---|
| Time: a lease may run out at any moment | | |
| Job payloads | | |
| Producers: every job is in the queue at the start | | |
| The dead-letter queue's own consumers | | |
| | | |

## The environment

| Fault | In the model? | If not, why not, and what bug it could hide |
|---|---|---|
| A worker crashes mid-run | | |
| A handler finishes after its lease ran out | | |
| A handler fails on a healthy job | | |
| The queue itself crashes | | |
| An ack is lost or repeated on the network | | |

## Bounds

| Constant | Value in the grader's cfgs | Value in the implementations | Why the small value is big enough |
|---|---|---|---|
| `Jobs` | `{j1, j2}` | | |
| `Workers` | `{w1, w2}` | | |
| `Poison` | `{j2}` | | |
| `MaxReceives` | 2 | 3 | |

## Fairness

| Conjunct | The sentence it stands for | The mechanism that makes it true | What would break it |
|---|---|---|---|
| | | | |

## Symmetry

Which constants are interchangeable, and the argument: no action, property, witness or cfg names one of them, orders them or picks one with `CHOOSE`. Say why renaming `Jobs` is not sound here, which cfg uses `SYMMETRY`, and confirm it checks no liveness. Say what would make the reduction unsound, and whether TLC would tell you.

## The refinement

Your mapping onto `GateRef`, in one sentence per abstract variable, and which concrete steps are abstract stutters.

## What is not verified

At least five lines. Start with: the implementations' behavior on runs nobody logged.

## The claim

One sentence in the course's form: "TLC found no violation of ... in the model with ..., in which every action fired and the witnesses ... were reached."
