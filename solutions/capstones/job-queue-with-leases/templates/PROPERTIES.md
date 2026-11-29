<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Properties of the job queue (reference answer)

The course's filled-in version of `capstones/job-queue-with-leases/templates/PROPERTIES.md`. The formulas are in `solutions/capstones/job-queue-with-leases/spec/JobQueueProps.tla`. "M" means the hand mutant of that number in `spec/mutants/`. Each mutant was checked against each clause of `Safety`, against `AckRule` and against `Liveness` on its own, under the grader's constants, with deadlock checking off as the grader does; the tables list every mutant each of them caught. To repeat a cell, put the mutant's `JobQueue.tla` in a copy of `spec/`, check that one property alone with `CHECK_DEADLOCK FALSE`, and read TLC's `Invariant ... is violated` or `Temporal property ... was violated`. This replaces the template's "What TLC printed" column.

## Safety

| Owner's sentence | Conjunct (for every job `j`) | Mutants it kills | Of those, killed by nothing else |
|---|---|---|---|
| 1. A job is marked done only if a handler run for it actually finished. | `status[j] = "done" => runs[j] >= 1` | M3 (acks on receive), M8 (counts only refused acks) | M8 |
| 2. Never more finished runs than deliveries. | `runs[j] <= receives[j]` | M6 (counts failures, not deliveries) | none |
| 3. No job is handed out more than `MaxReceives` times. | `receives[j] <= MaxReceives` | M1 (timer re-queues without counting), M4 (a dropped connection re-queues) | none |
| 4. Nothing goes to the dead-letter queue until it has used every delivery. | `status[j] = "dead" => receives[j] = MaxReceives` | M1, M2 (nack dead-letters at once), M4 | M2 |
| 5. What a state can show of the latest-receipt rule. | `\A w : (doing[w] = j /\ ticket[w] = receives[j]) => status[j] # "done"` | M3, M6, M7 (settles by job id) | none |

Clauses 2 and 3 have no mutant that only they kill. They stay because they are the owner's sentences, and the grader checks them another way: in every reachable state it builds a state that breaks exactly one of requirements 1 to 4, and `Safety` must reject it. A `Safety` without clause 2 or clause 3 accepts its probe.

Clause 5 is a stand-in. In this spec, where each delivery has its own number, the worker whose ack is accepted puts the job down in the same step, and done is final, it follows from the requirement; the requirement does not follow from it. It catches a stale ack only while the worker holding the latest delivery still holds it. If that worker puts the job down first, by a crash say, the job stays leased with nobody on the latest delivery, a stale ack can then mark it done, and no state shows it. M7 dies under clause 5 only because it also has a history where the latest holder is still there. The requirement itself is about a step, so it is `AckRule`, below.

## The step property

| Owner's sentence | `AckRule` (for every job `j`, in every step) | Mutants it kills | A history it catches that clause 5 misses |
|---|---|---|---|
| 5. Only an ack that carries the job's latest receipt can mark it done. An ack with an old receipt changes nothing in the queue. | if `j` becomes done, some worker held `j`'s latest delivery before the step and is idle after it; and a worker that puts down an older delivery of `j` leaves `status[j]` and `receives[j]` as they were | M3, M7 | `w1` holds delivery 1, its lease runs out, `w2` receives delivery 2 and crashes, then `w1`'s ack marks the job done |

The second half is a little stronger than the owner's sentence: it covers a late nack and a crash with an old receipt, not only an ack. `AckRule` reads "latest" as `ticket[w] = receives[j]`, so it is blind in a spec that gives two deliveries one number, as M6 does; clauses 2 and 5 catch M6. Neither half mentions `Ack` or `LeaseCurrent`, so a spec that settled by some other route would still be judged by it.

## Liveness

| Owner's sentence | Formula | Fairness it needs | Shown failing without it |
|---|---|---|---|
| 6. No job waits forever. | `\A j \in Jobs : <>(status[j] \in {"done", "dead"})` | weak fairness on `Expire(j)` per job, on a worker's answer (`Ack \/ LateAck \/ Nack \/ LateNack`) per worker, and on a worker getting some job (`\E j : Receive(w, j)`) per worker | It also kills M1, M4 and M6, which can hand a job out without end. M5 drops the timer's fairness: a crashed worker's job stays leased forever, and of these properties only `Liveness` kills it. Without fairness on receiving, `Liveness` (and the hidden check like it) fails: both workers idle, `j1` queued, and nothing happens again. |

## Refinement

| What `GateRef` promises | Mapping | A wrong mapping, and what breaks |
|---|---|---|
| `outcome` | `"done"` or `"dead"` when `status` is final, else `"pending"` | mapping `"leased"` to `"done"` breaks `Ref!Spec` at the first receive: the abstract job ends without a finished run |
| `runs` | `runs` | mapping `runs` to `receives` lets the first delivery pass as a duplicate run (`ExtraRun`) and breaks `Ref!Spec` at the first ack: the abstract job ends as done with no new finished run |

`LateAck` maps to `ExtraRun`, `Ack` to `Finish`, a nack or expiry to the dead-letter queue to `GiveUp`, and every other step is an abstract stutter.

## What no property here says

- How many times a handler runs for a job that ends up done. At least once is all; `runs` may reach `MaxReceives`.
- That a job whose handler succeeded is never dead-lettered. A late ack after the last lease ran out leaves the job dead with `runs[j] >= 1`, in the reference spec too. Whether the owner accepts that is a question for the memo.
- Anything about the handler's own side effects outside the queue. `runs` counts successful runs; nothing makes them idempotent, and a failed run's partial effects are not counted.
