<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Agent orchestrator: the brief

This is the task text for the capstone, written by the course. It is not a fixture. It says what the system does, what its owner requires, what the world may do to it, and the interface the grader needs.

## The system

A team runs a coding pipeline made of agents. A *planner* holds a queue of coding tasks. It hands each task to a *worker* agent that has no task, and the worker writes the code. What the code says is not your concern. What happens next is.

A worker that has picked up a task asks a human to approve it. Approval belongs to the task, not the worker, and is never withdrawn. When the worker thinks its task is ready, it deploys a preview environment through a *deploy tool*. A deploy is the pipeline's only side effect, and the team is billed for every one. So no deploy may happen before the approval, and the planner gives the whole run a *budget*: a number of deploy calls it may make, retries included.

Every deploy call carries an *idempotency key*, a value the deploy tool uses to recognise a repeat. A task's key is made on its first call and written in the planner's log. Every later call for that task, by any worker, sends the same key. In the model, the key is the number of the call that made it: if the fourth call of the run is a task's first, that task's key is 4, and its retries send 4 again.

A worker learns that its request was *resolved*: the tool answered, or the request's deadline passed. It does not learn whether the deploy ran. For that it asks the tool about its task's key, and only then reports the task done. A worker sends a new call for its task only once its last request was resolved, so at most one request per task is ever on its way.

The planner can cancel a task that has not finished, for one of two reasons only: the approver missed the planner's deadline (the task is still not approved), or the budget can no longer pay for a deploy (every call of the budget has been made). Even then, it may cancel only a task that has not deployed and has no deploy pending: the task's key has not run, and no request for it is still on its way.

## What the owner requires

Turning these sentences into formulas over your variables is your job. The grader does not tell you how.

1. No task is deployed twice.
2. No task is deployed before a human approved it.
3. The run never makes more deploy calls than its budget.
4. A task the planner reports done was deployed, and a task it cancels never is.
5. Every task eventually ends, done or cancelled. You state the fairness this needs, and for every fairness condition you name the real mechanism behind it.

## What the world may do

- **Lose a request.** The network drops it, or its deadline passes before the tool sees it. Either way it never runs.
- **Crash a worker.** Workers crash at most `MaxCrashes` times in a run, counting all of them. A crashed worker forgets everything it held. The planner puts its task back in the queue. The planner's log (status, owner, approval, key) survives.
- **Never answer.** A human may never approve a task. Nothing forces an answer.
- **Retry at a bad moment.** After a timeout a worker may call again, even if its first request already ran and the reply was lost. The call is the worker's own step; what the world chooses is the timing, and so whether the request being retried has already run.

One thing the world does not do: **the deploy tool runs each key at most once.** That is an assumption about a service the team does not own. Write it down in `CONTRACT.md` and `DECISIONS.md`, because nothing in your spec can enforce it.

## Required interface

The grader runs its hidden checks against your module, so these names and meanings are fixed. Everything else is yours.

| Item | Value |
|---|---|
| Module | `Orchestrator`, in `spec/Orchestrator.tla` |
| CONSTANTS | `Tasks` (the grader uses `{t1, t2}`), `Workers` (`{w1, w2}`), `Budget` (`3`), `MaxCrashes` (`1`) |
| Supplied definitions | `Keys == 1..Budget`, `NoWorker == "none"` |
| `status` | `status[t]` is `"queued"`, `"working"`, `"done"` or `"cancelled"` |
| `owner` | `owner[t]` is the worker on `t`, or `NoWorker`; it is `NoWorker` unless `t` is working |
| `approved` | the set of tasks a human has approved |
| `key` | `key[t]` is `t`'s idempotency key, `0` until its first call |
| `spent` | deploy calls made so far, retries included |
| `wire` | the set of requests `<< t, k >>` on their way to the deploy tool |
| `seen` | the set of keys the deploy tool has run |
| `effects` | `effects[t]` is the number of preview environments really deployed for `t` |
| `crashes` | worker crashes so far |
| Operators | `vars`, `TypeOK`, `Init`, `Next` (supplied), `Spec` |
| Actions | `Dispatch(t, w)`, `Approve(t)`, `Call(t)`, `Execute(t, k)`, `Lose(t, k)`, `Confirm(t)`, `Cancel(t)`, `Crash(w)`, `Halt` |
| Witnesses (yours) | `RetryInFlightAfterRun`, `AllDoneAfterCrash`, `CancelledOutOfBudget`, named in your cfgs |
| `OrchestratorProps.tla` | `Safety` (a state predicate), `Liveness` (a temporal formula), `Ref` (your mapping onto `GateRef.tla`), `Refinement` (supplied), `WorkerSymmetry` |

`GateRef.tla` is the business view of the pipeline: a ledger in which each task is open, approved, deployed once and done, or cancelled without a deploy. It is supplied, and you do not edit it. Your orchestrator should refine it.

## The log

The planner implementations in `impl/` write one JSON record per step, and the simulator `impl/sim.py` adds the records only the world can see (the tool running a request, a request being lost). Each record is exactly one step of the spec, so a log is a behavior you can replay.

| Step | Record |
|---|---|
| `Dispatch` | `{"op":"dispatch","task":"t1","worker":"w1"}` |
| `Approve` | `{"op":"approve","task":"t1"}` |
| `Call` | `{"op":"call","task":"t1","key":1,"spent":1}`: the key the request carries, and `spent` after the call |
| `Execute` | `{"op":"execute","task":"t1","key":1,"ran":true}`: `ran` is false when the tool recognised a repeat |
| `Lose` | `{"op":"lose","task":"t1","key":1}` |
| `Confirm` | `{"op":"confirm","task":"t1"}` |
| `Cancel` | `{"op":"cancel","task":"t1"}` |
| `Crash` | `{"op":"crash","worker":"w1"}` |

The simulator's runs have three tasks, two workers, a budget of five and at most one crash; every trace cfg in `spec/` says so. Lines that start with `{"#":` are comments, and `./tla validate` skips them. `orch_a-nodedupe-seed2.ndjson` comes from `sim.py --no-dedupe`, a deploy tool that runs every request it receives: the one log in which the world breaks its side of the contract.

## What the grader checks

`./tla check --capstone agent-orchestrator` runs the steps below; `./tla progress` records the result. The step about your cfg you can also run yourself with `./tla check`, and the trace step with your trace cfgs and `./tla validate`. The other steps use the course's hidden material.

1. **Interface:** every name in the table exists.
2. **Your cfg:** `spec/Orchestrator.cfg` meets its goal, with every action firing and your three witnesses reached, and every other cfg in `spec/` that has a goal meets it.
3. **Hidden properties:** a hidden set of invariants, action properties and a liveness property, each a sentence of this brief, hold on your spec.
4. **Coverage:** every action in the table fires under the hidden checks.
5. **Hidden witnesses:** your spec reaches states that only a working pipeline reaches. A missed one comes back as a named failure with a lesson to revisit; the list is not a checklist to aim at, and the way to pass it is a spec that does what this brief says.
6. **Your properties:** `Safety` and `Liveness` hold on the reference spec and catch every hand-written mutant, and every systematic mutant the reference properties catch. A surviving hand mutant is named, with the lesson to revisit.
7. **Refinement:** your spec implements `Ref!Spec`.
8. **Trace validation:** your TraceSpec accepts the run of the correct implementation (`orch_a`) and rejects the run of the wrong one (`orch_b`) at the first record no behavior of your spec can match. You get both verdicts yourself, from the trace cfgs in `spec/` and from `./tla validate`. The grader also replays the agent's committed logs, and each must get the verdict the reference gives it; a disagreement names the log and your verdict, never the reference's.

It does not check that your fairness conditions are honest about the world, that your bounds are big enough, or anything about the agents' code beyond the runs that were logged. Those are what `DECISIONS.md` and `MEMO.md` are for.
