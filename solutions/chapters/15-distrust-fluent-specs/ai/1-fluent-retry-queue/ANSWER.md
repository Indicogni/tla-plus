<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai1 · Answer

**Verdict: flawed.** Tags: `missing-frame`, `model-too-small`, and in the message, `overclaimed-evidence`.

**What the message got right, and what it did not.** Its three bullet points are true: TLC finds no violation with `MaxAttempts = 1`, every action fires, and `AllSettled` is reached. Its last paragraph is a guess: "a larger `MaxAttempts` only adds more retries of the same shape" was never run. With one attempt per job, `Fail` can only take its `DeadLetter` branch, because a job reaches `Fail` only after `Deliver` has raised its count to `MaxAttempts`. Coverage counted `Fail` and could not see that half of it was dead code.

**The flaw.** `Requeue(j)` puts `j` back in `pending` and holds `inflight` unchanged, so the job is waiting and running at once. The frame is complete, so TLC computes the step without complaint; it is complete and wrong.

**The counterexample.** With `MaxAttempts = 2`, the smallest value that lets a job be retried, TLC reports a violation of `NoDoubleDelivery` at once: a worker takes a job, the attempt fails, and the job is in `pending` while still in `inflight`. The solution's `output/RetryQueue.cfg` is the assistant's cfg with that one constant changed and a comment saying why.

**The repair.** `Requeue` takes the job out of `inflight` as it puts it into `pending`. The repaired spec, in `fixed/`, passes with `MaxAttempts = 2`, every action firing, `AllSettled` reached, and a second witness, `Retried` (a job acknowledged after more than one attempt), that only the retry branch can reach. That witness is the one the assistant's cfg needed: it would have failed on the original model, not passed.

**Two sentences for the notes.** `Requeue` leaves a requeued job in `inflight`, so it is waiting and running at once, which breaks `NoDoubleDelivery` as soon as a job is retried. The assistant's cfg allowed one attempt per job, so no job was ever retried, and "every action fires" was true because coverage counts `Fail`, not its branches.
