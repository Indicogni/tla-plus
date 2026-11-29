<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Brief: a job queue with leases

This is the task text for the capstone. It is not a fixture. The owner's words are in the first section; everything after it is the interface you build to.

## What the owner wants

The team runs background jobs through a queue. A worker asks for a job, gets one, and holds a **lease** on it: for a while, no other worker can see that job. When the handler succeeds, the worker **acks** and the job is done. When the handler fails, the worker **nacks** and the queue takes the job back. When the worker goes quiet, the lease runs out and the queue takes the job back anyway. Every hand-out counts as one **delivery**, and the receipt the worker gets names it.

Two things make this hard. A worker whose lease ran out does not know it, so it may finish its run after the job has gone to somebody else: the queue promises **at least once**, never exactly once. And some jobs are **poison**: their handler fails every time, so after `MaxReceives` deliveries the queue parks them in the **dead-letter queue** instead of handing them out again.

The queue cannot see crashes. A crashed worker restarts empty-handed, and its lease runs out like any other.

The owner's requirements, in the owner's words:

1. "A job is marked done only if a handler run for it actually finished."
2. "Every finished run traces back to a delivery: a job's handler never finishes more often than the job was handed out."
3. "No job is handed out more than `MaxReceives` times."
4. "Nothing goes to the dead-letter queue until it has used every delivery it was allowed."
5. "Only an ack that carries the job's latest receipt can mark it done. An ack with an old receipt changes nothing in the queue."
6. "No job waits forever: every job ends up done or dead-lettered."

Turning these into properties, and choosing the fairness that `Liveness` needs, is your job. Assume only what operations can deliver: the visibility timer fires, a handler returns unless its worker crashes first, and an idle worker that keeps polling is served while a job is waiting. Your fairness may promise only that something happens, never which outcome (a success or a failure, an answer in time or a late one), and none of it may cover `Crash`.

The first four requirements are about states: each says what no reachable state may look like, so together they are `Safety`, a state predicate. The fifth is about a step: which step may mark a job done, and what an ack with an old receipt may change. A state cannot see a step, so write the fifth requirement in full as `AckRule`, an action property (`[][...]_vars`). A state can still show one consequence of it; put that consequence in `Safety` too, because the grader holds hand mutants against `Safety` and `Liveness` only, and say in `PROPERTIES.md` how much weaker it is than `AckRule`.

The owner also has an abstract spec, `spec/GateRef.tla`, that says what the queue promises with no workers or leases in sight. Your spec must implement it.

## Required interface

| Item | Value |
|---|---|
| Module | `JobQueue` (in `spec/JobQueue.tla`) |
| CONSTANTS | `Jobs` (the grader uses `{j1, j2}`, model values), `Workers` (`{w1, w2}`), `Poison` (`{j2}`), `MaxReceives` (2) |
| VARIABLES | `status` (each job: `"queued"`, `"leased"`, `"done"` or `"dead"`), `receives` (deliveries of each job so far), `runs` (handler runs that succeeded, per job; a run that fails and nacks, on time or late, does not count), `doing` (each worker's job, or `"idle"`), `ticket` (the delivery the worker's lease is for, 0 when idle) |
| Supplied | `vars`, `Next`, the action names with their parameters, a comment above each saying what it models |
| You write | helper definitions, `TypeOK`, `Init`, every action, `Spec` (with its fairness), the witnesses `RanTwice` and `PoisonParked` |
| Actions | `Receive(w, j)`, `Ack(w)`, `LateAck(w)`, `Nack(w)`, `LateNack(w)`, `Crash(w)`, `Expire(j)`, `Drained` |
| Properties (`spec/JobQueueProps.tla`) | `Safety`, a state predicate (the first four requirements, and what a state can show of the fifth); `AckRule`, an action property (the fifth requirement in full); `Liveness`, a temporal formula; `Ref`, your refinement mapping onto `GateRef` |
| Your cfg (`spec/JobQueue.cfg`) | the grader's constants and `TypeOK`; it must pass with every action firing and both witnesses reached, deadlock checking on |
| TraceSpec (`spec/MCJobQueueTrace.tla`) | one matcher per log record, below |

Do not rename anything, and do not edit `GateRef.tla`, the trace cfg headers, the supplied parts of `MCJobQueueTrace.tla`, `impl/`, `spec/calibration/` or the logs.

## The log

The implementations write one JSON object per line. Each record is one step of `JobQueue`. The queue writes every record except `crash`, which the test harness writes because the queue cannot see a crash.

| Record | Step of `JobQueue` |
|---|---|
| `{"op":"receive","w":"w1","job":"j1","n":2}` | `Receive`: worker `w1` gets `j1`, and this is delivery number `n` |
| `{"op":"ack","w":"w1","job":"j1","n":2,"ok":true}` | `Ack`: the queue accepted the ack for delivery `n` |
| `{"op":"ack","w":"w1","job":"j1","n":2,"ok":false}` | `LateAck`: the handler finished, the queue refused the ack |
| `{"op":"nack","w":"w1","job":"j1","n":2,"ok":true,"to":"queued"}` | `Nack`: the queue took the job back; `to` is where it went, `"queued"` or `"dead"` |
| `{"op":"nack","w":"w1","job":"j1","n":2,"ok":false}` | `LateNack`: the queue ignored the nack |
| `{"op":"expire","job":"j1","to":"dead"}` | `Expire`: the lease ran out; `to` is where the job went |
| `{"op":"crash","w":"w1"}` | `Crash`: written by the harness |

A record says who, which job, which delivery and where the job went. A matcher in your TraceSpec should use your spec's own action for the step and check only what the record adds. If it restates a guard, a guard you got wrong in `JobQueue.tla` can go unnoticed.

The implementations use `MAX_RECEIVES = 3`, so the trace cfgs set `MaxReceives = 3`. Jobs and workers are strings there, because the log names them as strings.

A TraceSpec that accepts a correct log can still be wrong: a matcher that ignores `ok` or `to` accepts good logs too. So `spec/` also holds calibration cfgs, `MCJobQueueTrace.<name>.cfg`. Each replays a log of implementation A that the course edited by hand at one record, and its goal names the record your TraceSpec must reject. The edits are in the logs' first comment records, in `spec/calibration/`.

## What the grader checks

`./tla check --capstone job-queue-with-leases` ("Grade the spec" in `README.md`) runs the seven numbered checks on a scratch copy of `spec/`. Then it grades every cfg in `spec/` that has a goal, and last it replays every other committed log of A, B and the agent against your TraceSpec: each must get the verdict the reference gives it. A disagreement names the log and your verdict, never the reference's.

1. Every name in the interface exists.
2. Your `JobQueue.cfg` passes, with every action firing and both witnesses reached.
3. Hidden properties hold on your spec: what done and dead mean, how runs relate to deliveries, who may settle a job (the latest-receipt rule in full, as a step property), what a poison job can never do, how many deliveries a job may have, that at most one worker holds a job's latest delivery, that an ended job stays ended, and, under your fairness, that every job settles. The same check makes sure your `Safety` says each of the first four requirements: in every reachable state it builds a state that breaks exactly one of them, and your `Safety` must reject it.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a job that ran twice and was done once, a poison job dead-lettered because its last lease ran out while the worker on that delivery was still running it, and a worker still running a job that another worker already finished.
6. Your `Safety` and `Liveness` hold on the reference spec and catch every hand mutant, and every systematic mutant the reference properties catch. A surviving hand mutant is named, with the lesson to revisit.
7. Your spec implements `Ref!Spec` and `Ref!Liveness`.

**You can run this one yourself, and the grader runs it too:** `./tla check capstones/job-queue-with-leases/spec`. Every cfg in `spec/` meets its goal: your TraceSpec accepts a log of implementation A that the course has replayed against the reference spec, and rejects each calibration log at its named record.

Nothing checks that your fairness is the weakest that works, that your symmetry argument is sound, or that your write-up is honest; the rubric covers those, and you mark it yourself. Fairness written as `WF` or `SF` of actions that imply `Next` can always be met (the spec is machine closed: *Specifying Systems*, section 8.9.2). Any other liveness assumption in `Spec` may be one no behavior satisfies, which makes every liveness check pass vacuously, and nothing here would notice.
