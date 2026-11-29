<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions: the agent orchestrator (model answer)

A model answer, written by the course, for the reference spec in `solutions/capstones/agent-orchestrator/spec/`.

## Abstractions

| Left out or merged | Why it is safe | What would make it unsafe |
|---|---|---|
| The code the workers write, and whether it is any good | No requirement mentions it. The owner's requirements are about deploys, approvals, money and termination. | A requirement such as "only passing builds are deployed". Then a `Build` step and its result belong in the spec. |
| Time, deadlines and timeouts | Each becomes the nondeterministic choice it causes: a request is lost or not, a worker retries or confirms, the planner cancels or waits. A deadline that fires early or late is one of those choices. | A requirement with a number of seconds in it, or a deadline the planner can misjudge so that an expired request still runs. The second is excluded by an assumption in `CONTRACT.md`. |
| The reply to a deploy call | The worker never learns from a reply whether its deploy ran; it learns that the request was resolved, and asks the tool. Modelling replies would add states and no new behavior of the planner. | A planner that trusts a reply. Then a reply that can be lost or duplicated must be modelled, as in chapter 08. |
| The approver's identity | Only the fact of approval matters, and approval is never withdrawn. | Separation of duties ("the task's author may not approve it"). |
| How keys are made | A key is the number of the call that made it, so keys are unique by construction, and the model needs no key generator. | Keys that can collide across tasks. Then `seen` must hold `<< task, key >>` pairs, or a collision is a second bug to find. |
| The deploy tool's internals | Merged into `Execute`: it runs a key it has not seen, and recognises one it has. This is an assumption, stated in the contract. | A tool whose deduplication window expires. |
| One planner | Merged with its durable log; the planner itself never crashes in the model. | A planner that restarts from a log written asynchronously. |
| When a retry happens | `BRIEF.md` says a worker retries "after a timeout"; the model lets `Call` happen any time the worker's last request was resolved and the budget lasts. A timeout is one way a request is resolved, and any moment after it is a possible retry. | A retry sent while the first request is still in flight. `wire` is a set, so two copies of one request would be one element, and losing one would lose both: the model would forget a request the real world still has. `Call`'s guard (nothing for the task in flight) forbids that run, so trace validation rejects an implementation that sends one. The guard adds no reachable state (a call while one is in flight reaches the same state as a call after a loss), which is why no property here can catch its absence. |
| When the planner cancels | The deadline and the budget check become `Cancel`'s guard: an unapproved task, or a spent budget. The deadline itself has no clock; it may fire at any moment while the task is unapproved, including before its first dispatch. | A deadline that can fire for an approved task. Then the guard is too weak, and fairness on `Cancel` would let `Liveness` hold by cancelling healthy tasks. `CancelReason` (`PROPERTIES.md`, row C) rejects such a guard: `MCMutants.M11.cfg`. |
| A crash and its recovery | One step: the worker forgets its task and the planner requeues it, atomically. | A planner that notices a crash late, so that a task is briefly owned by a dead worker. Between the two steps a second dispatch or a cancel could interleave; the model would need a `Requeue` step of its own. |

## Bounds

| Constant | Value | Big enough because |
|---|---|---|
| `Tasks` | `{t1, t2}` | Two tasks compete for the budget, so one task's calls can exhaust it for the other, and a crash can hit one task while the other runs. Every hand mutant's violation needs only one task; the second is there for budget contention and for the refinement mapping to be tested on more than one ledger row. |
| `Workers` | `{w1, w2}` | Both tasks can be in progress at once, so `Dispatch`'s free-worker guard matters (with `t1` on `w1`, `t2` may not go to `w1`), and a crash can hit one worker while the other is busy. With as many workers as tasks, no queued task ever waits for a free worker; that needs more tasks than workers, and was not checked. |
| `Budget` | `3` | A double deploy needs a retry after a run: two calls for one task. Three leaves one call for the other task, so the retry and the contention fit in one run. A budget overrun (M4) needs `Budget + 1` calls, which one task can make alone. A cancel of an approved task needs the whole budget spent, and a cancel with a request in flight (M5) needs that with the last call still on its way: one task, two lost calls and a third, which fits. |
| `MaxCrashes` | `1` | The one crash mutant (M2) needs one crash: the worker that picks the task up afterwards calls with a new key. Two crashes were not checked. |

This is a small-scope claim, not a proof: every scenario we could name that breaks a requirement fits in these bounds, and TLC searched every behavior within them. A bug that needs three tasks, or two crashes, would not be found. The eleven mutants are the scenarios we named; `PROPERTIES.md` lists the cfg that shows each one rejected.

## Symmetry

`WorkerSymmetry == Permutations(Workers)`, used in `OrchestratorProps.symmetry.cfg` with `Safety` only. No action names a particular worker, compares two, or orders them; every action quantifies over all of them, and the workers appear only as values of `owner`. So swapping `w1` and `w2` in any behavior gives a behavior of the spec. Every invariant checked is unchanged by any permutation of `Workers`: `TypeOK` mentions only the whole set, and `Safety` does not mention workers. The symmetric run finds {{fact solutions/capstones/agent-orchestrator/spec/OrchestratorProps.symmetry distinct}} distinct states where the full run finds {{fact solutions/capstones/agent-orchestrator/spec/OrchestratorProps distinct}}, both with no violation, every action fired and every witness reached.

Tasks are interchangeable too, since keys depend on the order of calls and not on task names. Adding `Permutations(Tasks)` would be sound; we kept to workers so that the argument stays one paragraph.

No symmetry for liveness. TLC's liveness checking under symmetry can miss a violation, so `OrchestratorProps.live.cfg` runs on the full state space.

## Refinement

`Ref` maps the ledger as follows: a finished task's ledger entry is its status; an unfinished task is `"approved"` if a human approved it and `"open"` otherwise; the ledger's `deploys` are `effects`.

| Orchestrator step | `GateRef` step |
|---|---|
| `Dispatch`, `Call`, `Lose`, `Crash`, `Halt` | stutters: the ledger does not change |
| `Approve(t)` | `ApproveTask(t)` |
| `Execute(t, k)` for a new key | `DeployTask(t)` |
| `Execute(t, k)` for a key already run | stutters |
| `Confirm(t)` | `FinishTask(t)` |
| `Cancel(t)` | `CancelTask(t)` |

## Not verified

- **The deploy tool deduplicates.** Assumed, not checked. With deduplication off, a retry that reaches the tool after its key ran deploys again: `orch_a-nodedupe-seed2` is rejected at record 13, the second run of key 1 (`MCOrchestratorTrace.nodedupe.cfg`).
- **Expired requests never run.** Assumed. `Cancel` is safe only because of it.
- **Implementations, beyond the runs that were logged.** Trace validation accepted `orch_a`'s committed log. More runs are a command away (`./tla validate orch_a --seed k`), and the contract's acceptance asks for seeds that CI draws at random, but a verdict covers only the runs that happened and the code paths they took.
- **Liveness in the real world.** TLC found no liveness violation under the stated fairness, with `Budget = 3` and two tasks. If the planner's timer is not running, the worker's retry loop has stopped, or the tool stops processing requests, tasks can wait forever and nothing here notices.
- **Anything about the agents' judgement.** Whether the code is correct, whether the approver reads it, whether a task should exist.
- **One task per worker.** No property here mentions `owner`, so none can catch a `Dispatch` that hands a second task to a busy worker; only the guard says so.
- **Larger systems.** Three tasks, three workers or two crashes were not checked.
