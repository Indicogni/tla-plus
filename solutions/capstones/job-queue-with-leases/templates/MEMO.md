<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Memo: the job queue with leases (reference answer)

The course's filled-in version of `capstones/job-queue-with-leases/templates/MEMO.md`. Yours will differ in wording; outside "What the model found", whose build history is only an example, it should not differ in what it claims.

**To:** a sceptical teammate. **About:** what the job queue model tells us, and what it does not.

## The claim

I wrote the queue as a spec (`spec/JobQueue.tla`) and the owner's requirements as properties (`spec/JobQueueProps.tla`). With two workers, two jobs (one poison) and two deliveries per job, under three fairness assumptions, each a real mechanism, TLC found no violation of them, nor of `Ref!Spec` and `Ref!Liveness` in that same model. Every action fired; the witnesses show a job run twice and done once, and a poison job parked. Bounds and gaps: `DECISIONS.md`.

## What the model found

My first `Expire` re-queued every timed-out job; only `Nack` checked the count. TLC handed a job out a third time by expiry alone. Both paths now share one helper.

My first encoding of the fifth requirement was a state predicate: while a worker holds the latest delivery, the job is not done. It killed the settle-by-id mutant. But if the latest holder crashes first, a stale ack can mark the job done and no state shows it. The requirement is about a step, so it is now `AckRule`, an action property.

## The two implementations

B is wrong. Its seed 7 log is rejected at record 10: an expiry re-queues the poison job after its third delivery, where the spec dead-letters it. The line is B's `tick`, which sets `"queued"` without calling `_returned`. B's seed 11 log is accepted: no lease runs out on a last delivery there. A's seeds 23 and 33 are accepted: two runs that conform. A is not proved right.

## The handoff

1. **What the spec caught.** The agent settles by job id. Its seed 26 log is rejected at record 6: `w2` acks delivery 2 of `j1` and the queue says yes while `w1` holds delivery 3. The line is `_settleable`, which never looks at the receipt.
2. **What it could not catch.** Seed 13 is accepted: no job is handed out again while an earlier worker is still on it. Time is abstracted, so an always-too-short lease passes every check, and no log shows a handler's side effects.
3. **What I would tighten.** The code breaks `GIVEN-CONTRACT.md`: seed 26 fails acceptance item 2, and the ack row points at `Ack`, which compares the receipt. The contract made that easy to argue away: the row's words said only "out on a lease", and nothing said the formula wins or forbade calling a rejection strictness. I put the receipt in the guard's words, made the formula the contract, added `AckRule`, required seeds with a late answer after a redelivery, and made loosening a check an owner's issue, never part of a build.
4. **What the message claimed, and what I checked.** I replayed both logs. The message suggests dropping the receipt comparison from `Holds`. I tried it: seed 26 is still rejected at record 6, because the refusal comes from the receipt check in my `Ack`, and the receipt calibration log is now accepted. Making seed 26 pass would take the receipt out of the spec's guard: a change to the contract, not the check.

## What I am asking you to believe, and what not

Believe that the queue's rules keep the five safety promises in a small model and, under the three fairness assumptions, settle every job; and that B and the agent's build each break one on a run we can replay. Do not believe that A is correct, that the lease length is right, or that our handlers are idempotent. A failure the model cannot see: a lease shorter than the handler. Every check passes, and each slow job runs `MaxReceives` times, then is dead-lettered.
