<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Contract: the agent orchestrator

Template, written by the course. Copy it to `capstones/agent-orchestrator/CONTRACT.md` and fill it in. This is the file you hand to an implementer, human or agent, so write it for someone who has not read the brief. Chapter 14's `specs/CONTRACT.md` shows the shape; do not copy its words.

## What the planner does

One paragraph: tasks, workers, approval, the deploy tool, keys, budget, cancellation.

## Files and owners

| File | What it is | Who may change it |
|---|---|---|
| `spec/Orchestrator.tla` | | |
| `spec/OrchestratorProps.tla` | | |
| `spec/MCOrchestratorTrace.tla` and its cfgs | | |
| `CONTRACT.md` | | |
| the implementation | | |

Say what happens to a pull request that changes a file in a row it does not own.

## Interface

For each step: when the planner may take it (point at the guard in `Orchestrator.tla`, do not restate it in prose that could drift), and what it changes.

| Step | Allowed when | Effect |
|---|---|---|
| dispatch | | |
| approve | | |
| call | | |
| confirm | | |
| cancel | | |
| crash recovery | | |

## Environment assumptions

What the implementation may rely on and the spec cannot enforce. The deploy tool's deduplication belongs here. So does anything you assumed about deadlines, crashes and the approver.

## Logging plan

One record per step, at the moment the step happens. Use the format in `BRIEF.md`, and say who writes each record (planner, worker, simulator).

## Acceptance

The exact commands that accept a build, and which seeds or logs they run on. Say what an acceptance does not cover.

## Out of scope

What the contract does not promise, so that nobody reads a promise into silence.
