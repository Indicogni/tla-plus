<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Contract: the job queue with leases (reference answer)

The course's filled-in version of `capstones/job-queue-with-leases/templates/CONTRACT.md`, with the tightening the agent handoff taught. The first version is `capstones/job-queue-with-leases/impl/agent-handoff/GIVEN-CONTRACT.md`, the one the agent was handed; the parts marked **(added after the handoff)** are what it lacked.

## What the service does

A queue of jobs, served to workers. A worker receives a visible job and holds a lease on that delivery: the job is invisible to other workers until the worker acks it (the handler succeeded), nacks it (the handler failed), or the lease runs out. A nack or an expiry makes the job visible again, unless the job has used `MaxReceives` deliveries; then it goes to the dead-letter queue. Workers crash, handlers run slowly, and a worker whose lease ran out does not know it, so a handler may finish after its job has gone to somebody else. Delivery is at least once.

## Files and owners

| File | What it is | Who may change it |
|---|---|---|
| `JobQueue.tla` | the spec: every behavior the queue may have | the owner of the queue |
| `JobQueueProps.tla` | the properties and the refinement mapping onto `GateRef` | the owner |
| `GateRef.tla` | the abstract spec: what the queue promises to its users | the owner |
| `MCJobQueueTrace.tla` and every `.cfg` | the acceptance test and the models it runs on | the owner |
| `CONTRACT.md` | this file | the owner |
| the implementation's source files | an implementation | the implementer, human or agent |

An implementation's pull request changes files in the last row only. A pull request that also changes a row above it is a change to the contract: it is split out and reviewed by the owner on its own, before the implementation is looked at. **(added after the handoff)** A suggestion to loosen a check is welcome as an issue, never as part of the build.

## Interface

| Operation | Granted when (in `JobQueue.tla`) | Effect when granted | Effect when refused |
|---|---|---|---|
| `receive(w)` | the worker is idle and some job is `queued` (`Receive`) | the job is `leased`, its receive count goes up by one, and the worker gets the receipt `n`, the new count | nothing is handed out; nothing is logged |
| `ack(w, job, n)` | `LeaseCurrent`: `w` holds the job, the job is `leased`, **and** its receive count equals `n` | the job is `done` | nothing changes in the queue; the handler's run still happened (`LateAck`) |
| `nack(w, job, n)` | `LeaseCurrent`, as for `ack` | the job is `queued`, or `dead` once its count has reached `MaxReceives` (`Returned`) | nothing changes (`LateNack`) |
| the timer fires for `job` | the job is `leased` (`Expire`) | as for a granted nack | not applicable |

**(added after the handoff)** The receipt is part of the guard, not a label. Settling by job id alone is a different queue: it lets a worker whose lease ran out settle a delivery it does not hold, refuse the current holder's ack, and dead-letter a job mid-run. An implementation must compare the receipt.

**(added after the handoff)** Where a comment, a row of this table and a formula disagree, the formula is the contract.

## Properties

- `Safety`, a state predicate: done only after a finished run; never more finished runs than deliveries; at most `MaxReceives` deliveries; dead-lettered only after the last allowed delivery; **(added after the handoff)** and what a state can show of the latest-receipt rule.
- **(added after the handoff)** `AckRule`, an action property: only an ack that carries the latest receipt marks a job done, and an answer with an old receipt changes nothing in the queue.
- `Liveness`: every job ends up done or dead-lettered.
- `Ref!Spec` and `Ref!Liveness`: the queue implements `GateRef`.

The formulas are in `JobQueueProps.tla`; `PROPERTIES.md` explains each one.

## Assumptions about the environment

The implementation may rely on three things, the fairness in `Spec`: the visibility timer fires for every lease that is not settled; a handler that is running eventually returns, unless its worker crashes first; an idle worker keeps polling, and is served while a job is visible. These promise that something happens, never which outcome. It may not rely on: a worker staying up, a handler succeeding, a handler finishing within the lease, a client sending each ack once, or a poison job ever succeeding.

## Logging plan

| Event | Record | Written by |
|---|---|---|
| a delivery | `{"op":"receive","w":"w1","job":"j1","n":2}` | the queue, when it decides |
| an ack | `{"op":"ack","w":"w1","job":"j1","n":2,"ok":true}`, `ok` false when refused | the queue, when it decides |
| a nack | `{"op":"nack","w":"w1","job":"j1","n":2,"ok":true,"to":"queued"}`, no `to` when refused | the queue, when it decides |
| an expiry | `{"op":"expire","job":"j1","to":"dead"}` | the queue, when the timer fires |
| a crash | `{"op":"crash","w":"w1"}` | the harness, which can see it; the queue cannot |

Every record is written at the moment the decision takes effect, in the order the decisions happen. `n` is the receipt the worker presented, never the queue's current count.

## Acceptance

A build is accepted when all of these pass, run by CI with networking disabled:

1. `./tla check capstones/job-queue-with-leases/spec`: every cfg meets its goal; the model cfgs with every action firing and every witness reached, and each trace cfg with its trace verdict.
2. CI runs the harness itself on the seeds the owner lists, `./tla validate <path to the implementation's .py> --seed <k>`, and each reports "trace accepted", with `Safety` checked in every state of the replay. Logs supplied by the implementer prove nothing beyond their own run.
3. Every committed log that names the implementation is accepted.
4. **(added after the handoff)** Among the owner's seeds, at least one log contains an ack or nack from a worker whose job had already been handed out again to another worker. The owner checks the logs for it before accepting the seed list. A build whose runs never contain one has not been tested on the rule that matters most.

An accepted log covers the run it records and nothing else.

## Out of scope

Job payloads and handler side effects outside the queue (the handler must be idempotent on its own), producers, the dead-letter queue's consumers, the queue's own crashes and storage, clock skew, how long a lease lasts, and more than two workers or two jobs in the model. A change to any of these is a change to the contract.
