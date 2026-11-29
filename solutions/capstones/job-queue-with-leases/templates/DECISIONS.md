<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions about the job queue model (reference answer)

The course's filled-in version of `capstones/job-queue-with-leases/templates/DECISIONS.md`, for `solutions/capstones/job-queue-with-leases/spec/`.

## Abstractions

| What I left out or simplified | Why no requirement depends on it | What bug it could hide |
|---|---|---|
| Time: a lease may run out at any moment | Every requirement is about what happens when a lease runs out, never about when. "Any moment" covers every timeout setting at once, including a timeout shorter than every handler. | A lease that is always too short: correct but useless, every job dead-lettered. The model cannot say the timeout is sensible. |
| Job payloads | No requirement mentions them. | A handler whose effect depends on the payload, run twice. |
| Producers: every job is in the queue at the start | Jobs do not interact except through workers; a late arrival is a job whose first receive happens later. | Anything about enqueue: duplicate enqueues, a job enqueued after it was dead-lettered. |
| The dead-letter queue's consumers | `"dead"` is final in `GateRef` (an ended job stays ended), and no owner requirement says what happens after it. | A redrive tool that puts dead jobs back with their receive count intact. |
| The handler's result | `runs` counts successful runs only (`Ack`, `LateAck`); a failed run is a `Nack` or `LateNack` and is not counted. No requirement looks at a result. | A handler that succeeds with a wrong result, or fails after a partial side effect: neither shows in `runs`. |
| One atomic step per queue decision | The implementations are single-threaded, so each decision is one step there too. | A queue that checks the lease and changes the status in two steps, with a timer firing between them. |

## The environment

| Fault | In the model? | If not, why not, and what bug it could hide |
|---|---|---|
| A worker crashes mid-run | yes, `Crash` | |
| A handler finishes after its lease ran out | yes, `LateAck` and `LateNack` | |
| A handler fails on a healthy job | yes, `Nack` is allowed for every job | |
| The queue itself crashes | no | Its state is assumed durable. A queue that forgets receive counts on restart re-runs poison jobs forever. |
| An ack is lost or repeated on the network | no | A lost ack looks to the queue like a crash after the run: the lease runs out and `runs` is unchanged, although the handler's side effect happened. The model has no step in which a run succeeds inside a current lease without settling, so `runs` undercounts side effects there. A repeated ack is refused because the job is no longer leased (after a redelivery, because its receipt is old); a repeat from a worker that is already idle is no action of the model, and `Holds` rejects it in a trace. |

## Bounds

| Constant | Value in the grader's cfgs | Value in the implementations | Why the small value is big enough |
|---|---|---|---|
| `Jobs` | `{j1, j2}` | the same two names | One healthy, one poison. A third job adds more competition for the same two workers, not a new kind of race. |
| `Workers` | `{w1, w2}` | the same two names | The fewest that can race: a worker whose lease ran out and the worker that got the job next. The grader's hidden witness of a worker still running a job another worker finished, and the latest-receipt clause, both need two. |
| `Poison` | `{j2}` | `{"j2"}` | One poison job exercises the dead-letter path; a healthy job keeps the done path alive. |
| `MaxReceives` | 2 | 3 | The fewest that lets a job be handed out again at all. The trace cfgs use `MaxReceives = 3`, the implementations' value, so the same spec is checked at both. |

This is a small-scope claim: the bugs that matter here (a missing receive count, a stale receipt) show up with two workers and two deliveries. It is a claim, not a check.

## Fairness

| Conjunct | The sentence it stands for | The mechanism that makes it true | What would break it |
|---|---|---|---|
| `WF_vars(Expire(j))` per job | a lease that is never settled runs out | the visibility timer | a timer that is cancelled and never restarted (M5) |
| `WF_vars(Ack(w) \/ LateAck(w) \/ Nack(w) \/ LateNack(w))` per worker | a running handler returns, unless its worker crashes first | a handler timeout in the worker | a handler that hangs and holds its worker forever |
| `WF_vars(\E j \in Jobs : Receive(w, j))` per worker | an idle worker that keeps polling gets some job while one is visible | the polling loop | a worker that stops polling |

Each conjunct promises that something happens, never which outcome: not a success, not an answer in time. Nothing is fair about `Crash`: the model allows crashes and never needs one.

Weak fairness is enough, and strong fairness would add nothing. Only `Receive` makes a job leased again, and it uses up a delivery, which is bounded; every other step moves a worker to idle or a job one way. So the state graph has no cycles except stuttering, every behavior ends by stuttering in one state, and in that state an enabled action stays enabled. For the same reason the receive conjunct could be written per worker and job, per worker, or once for all workers, and `Liveness` would get the same verdict: each only forbids stopping while a receive is possible. I chose per worker because it is what polling promises. Per worker and job would be weaker, not stronger: a worker that receives any job is no longer idle, which disables `Receive(w, j)`, so per worker implies per pair. In a model with cycles, per pair would also allow a worker that idles forever while jobs take turns being queued. Strong fairness per pair would be the overclaim.

## Symmetry

`Workers` is interchangeable: `Init` treats every worker alike, every action quantifies over all of them, and no property, witness or cfg names one. Swapping `j1` and `j2` is not a symmetry, because `Poison` tells them apart. Only renamings that keep `Poison` fixed would be sound, and with one job of each kind the only such renaming is the identity. `JobQueueProps.symmetry.cfg` uses `SYMMETRY WorkerSymmetry` and checks `TypeOK` and `Safety` only. It finds {{fact solutions/capstones/job-queue-with-leases/spec/JobQueueProps.symmetry distinct}} distinct states where `JobQueueProps.cfg` finds {{fact solutions/capstones/job-queue-with-leases/spec/JobQueueProps distinct}}, both with every action firing and both witnesses reached. Symmetry reduction is sound only if `Init`, `Next`, the cfg and every checked property are unchanged by renaming workers. TLC does not check this. If any of them singled out a worker, for example an invariant about `w1` alone or an action that only `w2` may take, TLC could skip exactly the states that violate a property, and still report a pass. (Code that gives one worker priority is a different matter: the spec does not model priority at all, which is abstraction, not symmetry.) Liveness is never checked with symmetry.

## The refinement

`outcome[j]` is `status[j]` once the job is done or dead, and `"pending"` otherwise; `runs` maps to itself. `Ack` is `Finish`, `LateAck` is `ExtraRun`, a nack or expiry to `"dead"` is `GiveUp`, and every other step (receive, a nack or expiry back to the queue, a late nack, a crash, `Drained`) is an abstract stutter.

## What is not verified

- The implementations' behavior on runs nobody logged. Trace validation covers the committed seeds and any you run, nothing more.
- Variables the log does not carry. `runs` is reconstructed from acks; a handler effect that the queue never hears about is invisible.
- More than two workers, two jobs or two deliveries in the grader's model, and more than three deliveries in the trace cfgs.
- Whether the visibility timeout is long enough for the handlers. Time is abstracted.
- The queue's own crashes and storage.
- That the handlers are idempotent. The queue promises at least once, and the model counts the duplicates without judging them.
- That each fairness conjunct is true of the real system: the timer, the handler timeout, the polling loop. (That some behavior meets the fairness is not in doubt: each conjunct is weak fairness of an action that implies `Next`, so `Spec` is machine closed.)
- `AckRule` against the hand mutants. The grader holds mutants to `Safety` and `Liveness` only, so it sees the latest-receipt rule only through the fifth clause of `Safety`, the weaker state version. `JobQueueProps.cfg` checks `AckRule` on my spec, and the grader's hidden checks hold my spec to the same rule; nothing holds the mutants to it.

## The claim

TLC found no violation of `TypeOK`, `Safety`, `AckRule`, `Ref!Spec`, `Liveness` or `Ref!Liveness` in the model with `Jobs = {j1, j2}`, `Workers = {w1, w2}`, `Poison = {j2}` and `MaxReceives = 2`, under the fairness above, in which every action fired and the witnesses `RanTwice` and `PoisonParked` were reached.
