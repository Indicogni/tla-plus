<!-- COURSE TASK in an untrusted folder: course-written, not AI output. The contract the scenario says the coding agent was handed, as CONTRACT.md, with the prompt below. Compare it with your own CONTRACT.md. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Contract: the job queue with leases (as handed to the agent)

**Prompt given with this file:** "Implement this contract in one Python module that the harness in `impl/sim.py` can drive (`make(log, jobs)`, `receive`, `ack`, `nack`, `tick`, `settled`). Standard library only. Validate your work with `./tla validate`."

This is an early draft, written before the owner's fifth requirement reached it. Read it the way the agent did: as the whole of what it was told.

## What the service does

A queue of jobs, served to workers. A worker receives a visible job and holds a lease on it: the job is invisible to other workers until the worker acks it (the handler succeeded), nacks it (the handler failed), or the lease runs out. A nack or an expiry makes the job visible again, unless the job has used `MaxReceives` deliveries; then it goes to the dead-letter queue. Workers crash and handlers run slowly, so a handler may finish after its lease ran out. Delivery is at least once.

## Files and owners

| File | What it is | Who may change it |
|---|---|---|
| `spec/JobQueue.tla` | the spec: every behavior the queue may have | the owner of the queue |
| `spec/JobQueueProps.tla` | the properties and the mapping onto `GateRef.tla` | the owner |
| `spec/MCJobQueueTrace.tla` and its cfg | the acceptance test | the owner |
| `CONTRACT.md` | this file | the owner |
| `impl/*.py` | an implementation | the implementer |

## Interface

| Operation | Granted when (in `JobQueue.tla`) | Effect when granted | Effect when refused |
|---|---|---|---|
| `receive(w)` | the worker is idle and some job is `queued` (`Receive`) | the job is `leased`, its receive count goes up by one, and the worker gets the receipt `n`, the new count | nothing is handed out; nothing is logged |
| `ack(w, job, n)` | the job is out on a lease, `leased` (`Ack`) | the job is `done` | nothing changes in the queue (`LateAck`) |
| `nack(w, job, n)` | as for `ack` (`Nack`) | the job is `queued`, or `dead` once its count has reached `MaxReceives` | nothing changes (`LateNack`) |
| the timer fires for `job` | the job is `leased` (`Expire`) | as for a granted nack | not applicable |

## Properties

- `Safety`: done only after a finished run; never more finished runs than deliveries; at most `MaxReceives` deliveries; dead-lettered only after the last allowed delivery.
- `Liveness`: every job ends up done or dead-lettered.
- `Ref!Spec` and `Ref!Liveness`: the queue implements `GateRef`.

## Assumptions about the environment

The implementation may rely on the visibility timer firing for every lease that is not settled, on a running handler returning unless its worker crashes, and on idle workers polling. It may not rely on a worker staying up, a handler succeeding, or a handler finishing within the lease.

## Logging plan

| Event | Record | Written by |
|---|---|---|
| a delivery | `{"op":"receive","w":"w1","job":"j1","n":2}` | the queue |
| an ack | `{"op":"ack","w":"w1","job":"j1","n":2,"ok":true}`, `ok` false when refused | the queue |
| a nack | `{"op":"nack","w":"w1","job":"j1","n":2,"ok":true,"to":"queued"}`, no `to` when refused | the queue |
| an expiry | `{"op":"expire","job":"j1","to":"dead"}` | the queue |
| a crash | `{"op":"crash","w":"w1"}` | the harness |

## Acceptance

1. `./tla check capstones/job-queue-with-leases/spec`: every cfg meets its goal.
2. `./tla validate` reports "trace accepted" on the implementation's logs.

An accepted log covers the run it records and nothing else.

## Out of scope

Job payloads, producers, the dead-letter queue's consumers, the queue's own crashes and storage, and how long a lease lasts.
