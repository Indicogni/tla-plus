---
chapter: 16
title: Specifying agentic systems
part: VI
skills: [hostile-env, intent, acceptance, evidence]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16 · Specifying agentic systems

"No payment tool runs twice for one user intent." Does your retry loop agree?

An agent is a loop around a component that promises nothing: a language model. This chapter specifies the loop, not the model. The model becomes an oracle, a nondeterministic choice among every reply it could give, and TLC explores all of them. Around it you specify what you control: the budget that stops the loop, the approval gate in front of risky tools, side effects that must happen at most once under retries and crashes, labels that keep untrusted text from steering commands, and agents sharing a board without overwriting each other. Every check is about a small model of the harness, under stated assumptions: not the harness code, and not the model's judgement.

## Before you start

- Chapters 10 (fairness), 11 (refinement) and 13 (leases without clocks); chapter 15 for the habit of distrusting a fluent result.
- A working `./tla doctor` (see `START.md`).
- Time: the chapter page shows the estimate, generated from the lessons.

## Lessons

All five lessons are on the core track.

| ID | Lesson | What you do |
|---|---|---|
| 16-01 | The model is an oracle | Why fairness never makes a model answer; budgets and stated assumptions |
| 16-02 | AgentToolLoop | The agent loop as actions; an approval gate; models too small for their bug |
| 16-03 | At-most-once side effects | Timeouts, idempotency keys, crashes, and the service's half of the contract |
| 16-04 | Untrusted output as adversary | Labels, ghost origins, and a laundering step |
| 16-05 | A multi-agent task board | Zombie workers, fencing tokens, refinement to a queue, symmetry |

Each lesson has a Warm-up and a Core exercise in `exercises/`. 16-05 adds a Stretch, and there is one Mixed item.

## What else is here

- `specs/`: the lessons' models, with one small module per failure.
- `review/` (`16-review`): an agent teammate's output-repair loop to review.
- `ai/1-dedupe-in-memory/` (`16-ai1`): an AI's fix for a double charge, with its own evidence. Decide whether the conclusion follows.
- `ai/2-correct-approval/` (`16-ai2`): an AI-written refund approval flow. Decide, with evidence, whether it holds.
- `gate/` (`16-gate`): an email agent with an approval gate and at-most-once sending under crash; `gate/twin/` (`16-gate-twin`) files tickets. The skeletons supply the interface; you write the cfg.

After this chapter: `capstones/agent-orchestrator/` continues it. A planner hands tasks to worker agents through a costly tool, under approvals, a budget, lost requests and crashes, and you hand your contract to a coding agent and review what comes back. The other capstones are in `capstones/`.

## Run it

From the repository root:

```sh
./tla check 16-01
./tla check 16-review
./tla check --gate 16
```

Run delegated or AI-written code inside the dev container, and read every diff before you run it.

## Skills

`hostile-env` (modelling a hostile environment), `intent` (stating intent as properties), `acceptance` (acceptance criteria an implementer cannot game), `evidence` (knowing what a check covers).

## Elsewhere

- Web version: https://indicogni.com/learn/tla-plus/16-specifying-agentic-systems/
- Recaps: `CONCEPTS.md`. Hints and explanation checks: `HINTS.md`. Predictions without answers: `PREDICT.md`.
- Solutions: `solutions/chapters/16-specifying-agentic-systems/`.
- 16-02 follows the loop of the course *Build an AI Agent* (`/build-your-own/build-your-agent/` on the same site), with the budget check from that course's lesson on stopping.
