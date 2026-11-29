<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: a job queue with leases

This file is task text, not a fixture. Three hints for each of the four moves that stop most people. Open one at a time, and try again after each. Hint 3 is nearly the answer but never the formula. A capstone passed with a hint 3 open counts as "passed with help", in your own notes.

### Requirement 5 hint 1

Requirement 5 has two sentences, and both are about something that happens: a job becoming done, and an ack arriving. Write down the two states on either side of each event. Which variables differ between them, and which must not?

### Requirement 5 hint 2

Look at the step in which a job turns done. In the state before it, some worker sent that ack. What do you know about that worker, in the state before and in the state after? Then the other sentence: a worker whose ticket is not the job's latest delivery puts the job down. What may that step change about the job?

### Requirement 5 hint 3

`AckRule` uses `status`, `status'`, `doing`, `doing'`, `ticket` and `receives`, inside `[][...]_vars`. For the `Safety` clause, ask what a single state can still show after a wrong ack: who might still be holding what, while the job is already done? Then find a history that breaks the requirement and leaves no such state behind: that history is how much weaker the clause is.

### Fairness hint 1

Run `JobQueueProps.live.cfg` with no fairness at all and read the end of the trace. Which action was enabled in the last state and never taken? Is there something in the real world that makes it happen?

### Fairness hint 2

There are three mechanisms in `BRIEF.md`: a timer, a handler that returns, a worker that polls. Each is one conjunct. For each, ask "fair for whom": per job, per worker, or per pair. Choose the one the mechanism actually promises, not the one that is easiest to write.

### Fairness hint 3

The timer is about a job, so it quantifies over `Jobs`. A handler returning is about a worker and all four of its answers. Polling is about a worker getting some job, not a particular one. Leave `Crash` out, and check that the poison job still ends dead.

### Refinement mapping hint 1

`GateRef` has two variables, `outcome` and `runs`. For each, ask what an outside observer with no view of workers or leases would see in your state.

### Refinement mapping hint 2

`outcome` has three values and `status` has four. Two of yours look the same from outside. Then go through your actions one by one and say which abstract action each is, or whether it is a stutter.

### Refinement mapping hint 3

`outcome` is a function of `status` alone, with an `IF`. `runs` needs no translation. If `Ref!Spec` fails, the trace's last step is a concrete step your mapping turns into an abstract step that `GateRef` does not allow: name it.

### Expire matcher hint 1

An expire record has no worker and no receipt. What does it pin down that your `Expire` action leaves open?

### Expire matcher hint 2

Your `Expire(j)` already decides where the job goes. The record says where the implementation sent it. The matcher's job is to insist they agree, and not to compute the destination again.

### Expire matcher hint 3

Use `JQ!Expire` with the record's job, then check the one thing the record adds, `to`, against where your spec put the job. If `MCJobQueueTrace.expireto.cfg` says "trace-accepted", that comparison is missing.
