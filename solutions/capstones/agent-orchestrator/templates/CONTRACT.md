<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Contract: the agent orchestrator (model answer)

A model answer, written by the course. Yours will differ in words. Check that it says the same things. Two lines were added after the AI handoff, and are marked so: they close the drifts the handoff exposed.

## What the planner does

The planner holds a queue of coding tasks and hands each to a worker agent that has no task. A worker may deploy its task's preview environment, a billed side effect, only after a human has approved that task. Deploys go through a deploy tool that takes an idempotency key: a task's key is made on its first deploy call, recorded in the planner's log, and sent unchanged on every retry by any worker. Every call, retries included, counts against one budget for the whole run. A worker sends a new call only once its last one was resolved, and reports its task done only after the tool confirms that the task's key ran. The planner may cancel an unfinished task only when its approver missed the deadline or the budget is spent, and only if the task has not deployed and has no deploy pending.

## Files and owners

| File | What it is | Who may change it |
|---|---|---|
| `spec/Orchestrator.tla` | the spec: every behavior the pipeline may have | the owner |
| `spec/OrchestratorProps.tla` | the owner's requirements, the refinement mapping, the symmetry | the owner |
| `spec/MCOrchestratorTrace.tla` and its cfgs | the acceptance test: how a log is checked against the spec | the owner |
| `spec/GateRef.tla` | the business ledger the pipeline refines | the owner of the ledger, not of the pipeline |
| `CONTRACT.md` | this file | the owner |
| the planner code and its tests | an implementation | the implementer, human or agent |

An implementer's pull request changes files in the last row only. If it also changes a file above that row, it is two pull requests, and the first one needs the owner's review on its own. A suggestion to relax a guard or a property is welcome as an issue, with the log that motivated it; it is never part of the implementation's pull request.

## Interface

The guards are the formulas in `spec/Orchestrator.tla`; the table names each one and says what it is for, and does not restate it.

| Step | Allowed when (operator) | Effect |
|---|---|---|
| dispatch `t` to `w` | `Dispatch(t, w)`: a queued task, a free worker | `t` is working, owned by `w` |
| approve `t` | `Approve(t)`: a human's decision, once per task | `t` is approved, for good, across crashes |
| call deploy for `t` | `Call(t)`: approval, budget, one request at a time | the request carries `t`'s key, made now if this is the first call; the budget counter goes up by one |
| confirm `t` | `Confirm(t)`: the tool says `t`'s key ran | `t` is done, and its worker is free |
| cancel `t` | `Cancel(t)`: one of its two reasons, nothing deployed, nothing pending | `t` is cancelled, and its worker is free |
| a worker crashes | `Crash(w)` | `w`'s task is queued again, with its approval and key |

A request is *in flight* from the moment it is sent until the tool has handled it or its deadline has passed. The planner learns of the second through the deadline, never by guessing.

Every approval is a human's `approve` record. No configuration, label or flag may approve a task. *(Added after the handoff.)*

The planner may not rely on the tool discarding requests for cancelled tasks: `Cancel` waits until no request for the task is in flight, whatever the tool does. Whether the tool discards them is unconfirmed and outside this contract. *(Added after the handoff.)*

## Environment assumptions

- **The deploy tool runs each key at most once.** A repeat of a key it has run is answered without a second deploy. The planner relies on this and cannot enforce it. If the tool stops deduplicating, a retry that reaches it after the task's key already ran deploys the task a second time (`orch_a-nodedupe-seed2`, record 13).
- **A request whose deadline has passed never runs.** The tool refuses an expired request. Without this, "no request in flight" cannot be known, and `Cancel` is unsafe.
- **The planner's log is durable.** Status, owner, approval and key survive a crash. Workers keep nothing a crash could lose.
- **Nothing makes a human answer.** The planner's approval deadline ends a task whose approver never answers.
- **Every request is resolved.** The tool handles each request it receives, or the request's deadline passes. "Every task eventually ends" depends on it.
- **The team's own loops keep running.** The planner's scheduling pass and its timer, each worker's retry and confirmation loops. "Every task eventually ends" depends on them; a loop that stops can strand a task, and nothing in the spec notices.

## Logging plan

One record per step, written when the step happens, in the format of `BRIEF.md`, "The log". The planner writes `dispatch`, `approve`, `call`, `confirm`, `cancel` and `crash` records, and the tool writes `execute`. In the course the simulator writes `execute` and `lose`. In production nobody sees a request get lost: a `lose` record has to be derived for a request whose deadline passed with no `execute` record, which is sound only because the tool refuses expired requests. A `call` record carries the key actually sent and the budget counter after the call. Skipping a record, or writing one for a step that did not happen, fails acceptance.

## Acceptance

A build is accepted when all of these pass, in CI with networking disabled:

1. `./tla check capstones/agent-orchestrator/spec`: every cfg meets its expected outcome.
2. `./tla validate <impl> --seed k` reports "trace accepted" for every seed in a range that CI draws at random for each build and does not publish in advance. The TraceSpec checks `Safety` and the refinement during every replay.
3. Every committed log of the implementation, in `impl/fixtures/` and `impl/agent-handoff/fixtures/`, is accepted, except a log made with the tool's deduplication switched off (`sim.py --no-dedupe`), which must be rejected: in that run the tool broke its assumption.
4. A reviewer has read the diff against this contract. Item 2 covers the runs that happened, and only the code paths those runs took.

## Out of scope

What the agents write, how long anything takes, how deadlines are chosen, the content of a deploy, more than one planner, and the agents' judgement. A change to any of these is a change to the contract.
