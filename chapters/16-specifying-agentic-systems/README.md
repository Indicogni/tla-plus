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

An agent is a loop around a component that promises nothing: a language model. This chapter specifies the loop, not the model. The model becomes an oracle, a nondeterministic choice among every reply it could give, and TLC explores all of them. Around it you specify what you can control and must get right: the budget that stops the loop, the approval gate in front of risky tools, side effects that must happen at most once under retries and crashes, labels that keep untrusted text from steering commands, and several agents sharing a board without overwriting each other.

Be clear about what that buys. Every check here is about a small model of the harness, under stated assumptions: not the harness code, and not the model. None of it says the model's judgement is good.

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

Each lesson has a Warm-up and a Core exercise in `exercises/`, written from a skeleton with the cfg. 16-05 adds a Stretch (two agents sharing a budget), and there is one Mixed item.

## What else is here

- `specs/`: `OracleLoop`, `BudgetLoop`, `AgentToolLoop`, `ToolEffects`, `TaintRouting`, `TaskBoard`, `Queue`, and one small module per failure the lessons run.
- `review/` (`16-review`): an agent teammate's repair loop, and a budget that malformed replies do not touch.
- `ai/1-dedupe-in-memory/` (`16-ai1`): an AI's fix for a double charge, and a model with no crash in it.
- `ai/2-correct-approval/` (`16-ai2`): an AI-written refund approval flow. Decide, with evidence, whether it holds.
- `gate/` (`16-gate`): an email agent with an approval gate and at-most-once sending under crash. `gate/twin/` (`16-gate-twin`): an agent that files tickets. The skeletons supply the interface only; you write the cfg.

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
- Solutions: `solutions/chapters/16-specifying-agentic-systems/`, including the gate references and their mutants.
- The agent loop in 16-02 follows the steps of the course *Build an AI Agent* (`/build-your-own/build-your-agent/` on the same site).
