<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 10 · Fairness, derived

Three hints per exercise, review, AI item and gate. Open one at a time, and try again after each. Hint 3 is nearly the answer but never the whole formula. A gate passed with hint 3 open counts as "passed with help".

Each lesson also has "check your explanation": a good answer and a weak answer to its EXPLAIN IT prompts, with a line on why the weak one is weak. You grade your own notes; nobody else does.

### 10-01-ex1 hint 1

The requirement has the shape "whenever this, later that", for each process. Chapter 09 gave you one operator for exactly that shape.

### 10-01-ex1 hint 2

"This" is a process waiting; "that" is the same process in its critical section. The property must hold for every process in `Procs`, so the quantifier goes outside.

### 10-01-ex1 hint 3

For all `p` in `Procs`, `pc[p] = "waiting"` leads to `pc[p] = "cs"`. If the grader cfg fails, your formula asks something of idle processes; if `FairLock.cfg` or one of the two `MCFairLock` cfgs passes, your formula speaks for only one process, so check the quantifier.

### 10-01-ex2 hint 1

Your strategy has two phases. While `B` is idle, the only way to make `B` starve later is to let it ask. Once `B` waits, every step you allow must be a step that does not let `B` in.

### 10-01-ex2 hint 2

The rule says you may not stop while some `FairLock` step is possible. While `B` waits, `Acquire(B)` is sometimes possible, so you must always offer some other step. Which process can always move, whatever the state of the lock?

### 10-01-ex2 hint 3

Write `HostileNext` as two disjuncts guarded by `pc[B]`: when `B` is idle, allow only `Request(B)`; when `B` waits, allow any of `A`'s three actions. Check that in every state reachable this way, at least one of the steps you allow is enabled.

### 10-02-ex1 hint 1

In the last state of the trace there are calls and the car does nothing. Which of its four actions is enabled there, and stays enabled for ever in the stutter?

### 10-02-ex1 hint 2

Sort the five actions: which are the car's own, and which belong to the people in the building? A fairness conjunct is a promise about whoever performs the action, and the lift's controller can only keep promises about the car.

### 10-02-ex1 hint 3

One weak fairness conjunct for each of the car's four actions, and none on `Call`. If `MCElevator.cfg` fails, you wrote fairness on `Call`, or something stronger than the ceiling allows.

### 10-02-ex2 hint 1

Say weak fairness in words first: if an `act` step that changes `vars` is possible at every moment from some point on, such steps happen again and again.

### 10-02-ex2 hint 2

The formula is an implication: "possible, continuously" on the left, "happens, again and again" on the right. Which temporal operator says "from some point on, always", and which says "infinitely often"?

### 10-02-ex2 hint 3

"Possible" is `ENABLED` applied to the angle-bracket action, and both sides talk about the angle-bracket action, not the bare one; if `MCFairLock.next.cfg` fails, check the brackets. In a temporal property TLC accepts an action only in the forms `[]<>A`, `<>[]A` and `[][A]_v`, so a bare `<>` in front of the action is an error. If a converse cfg fails, your operator assumes too much, as the strong fairness hypothesis does.

### 10-03-ex1 hint 1

In the loop, the waiting speaker's `TakeMic` is enabled whenever the microphone is free, and disabled while the other speaker holds it. Is that "continuously" or "infinitely often"?

### 10-03-ex1 hint 2

`HandBack` is fine as it is: a speaker who holds the microphone can always hand it back, so its `HandBack` is enabled until it happens. Only the conjunct on taking the microphone needs to change.

### 10-03-ex1 hint 3

The new hypothesis has to cover an action that is disabled once per round and so never enabled for good: lesson 10-03 named the kind of fairness with that hypothesis. In the real panel, a moderator who keeps a list of raised hands is what keeps that promise.

### 10-03-ex2 hint 1

Never put fairness on `GetHungry`: the ceiling forbids it, and it would make every philosopher eat whether the table works or not. Start with `WF_vars` on `TakeFirst(p)`, `TakeSecond(p)` and `PutDown(p)` for every `p`.

### 10-03-ex2 hint 2

In the lasso under weak fairness, find the philosopher who holds one fork and waits for the other. Its pick-up is enabled whenever that fork lies on the table and disabled whenever the neighbour holds it. Strengthen that action, run again, and read the next lasso the same way: it may point at the other pick-up.

### 10-03-ex2 hint 3

The two pick-ups need the same change. `PutDown(p)` does not, because an eating philosopher can always put the forks down, and only its own `PutDown` stops it. Keep the quantifier outside every conjunct.

### 10-04-ex1 hint 1

Look at the last step of the trace. The philosopher who takes its second fork takes one that a neighbour already holds. Which guard of `TakeSecond` would have stopped it?

### 10-04-ex1 hint 2

`TakeFirst` already has the guard you need, for the first fork. `TakeSecond` needs the same guard for the second fork.

### 10-04-ex1 hint 3

Replace the placeholder with a condition that the second fork, `Second(p)`, lies on the table: `fork` maps it to `NoOne`. Strong fairness could not have done this, because fairness on `Next`'s actions never removes a step; only a guard does.

### 10-04-ex2 hint 1

"A thread that can run, and stays able to run, eventually runs" is weak fairness. Which actions are the lock's and the scheduler's to perform, and which is a process deciding it wants the lock?

### 10-04-ex2 hint 2

Ask, for each of the three actions, whose decision it is: the process's own, or the lock's and the scheduler's. Fairness goes only on the second kind, and only as much as the README's scheduler promises. If `PoliteLock.progress.cfg` or `MCPoliteLock.floor.cfg` fails, you left something out.

### 10-04-ex2 hint 3

`HonestSpec` is `Spec` with two quantified conjuncts of one kind. In the lasso, `B`'s `Acquire` is enabled only in the moments when `A` is idle and the lock is free; `A` asks again each time, which disables it. The design fix is to stop `A` from overtaking a waiting `B`, for example by queueing.

### 10-05-ex1 hint 1

In the loop, the courier's `Deliver` is enabled while `net` holds a claim, and disabled when the network has dropped every claim. Which kind of fairness asks something of an action like that?

### 10-05-ex1 hint 2

In PlusCal, `fair` is weak fairness on the whole process, and `fair+` is strong fairness. The keyword goes in front of `process`.

### 10-05-ex1 hint 3

You need the strongly fair keyword from lesson 10-05, on the courier and nowhere else. Delete the `\* GAP` marker and run the check so the engine retranslates; then find the courier's conjunct at the end of `Spec` in the translation and check which kind it is.

### 10-05-ex2 hint 1

`Lose` and `Retry` each change one variable, `inflight`, and leave the others alone. `Lose` happens while a request is in flight; `Retry` happens while none is, the order event has happened, and nothing is confirmed yet. `MCWebhook.cfg`'s `SendDiscipline` fails if a guard is missing.

### 10-05-ex2 hint 2

With weak fairness on both, the loop is send, lose, send, lose. In that loop, is `Deliver` enabled in every state, in some, or in none? Ask the same of `Retry`.

### 10-05-ex2 hint 3

The action that the loop shows enabled after every send and disabled after every loss needs the kind of fairness whose hypothesis is "infinitely often". The other one stays as it is. Nothing on `Lose` or `Fire`.

### 10-05-ex3 hint 1

Write `TypeOK`, `Init` and the cfg first, with `INVARIANT TypeOK` only, and run it. Then the three actions, one at a time. All ticket arithmetic wraps: use `% Size`.

### 10-05-ex3 hint 2

`TakeTicket(p)` gives `p` the dispenser's current number and moves the dispenser on. `Enter(p)` needs `p` waiting and its ticket equal to `serving`. `Leave(p)` moves `serving` on. Each action changes only the variables it must and keeps the rest `UNCHANGED`.

### 10-05-ex3 hint 3

Which action is a process deciding to ask, and which are the lock's job? Only the lock's actions get fairness, and the ticket lock's point is that the weaker kind is enough: a waiting process whose number is being served stays able to enter until it does, because nothing else changes `serving` while nobody is inside. The cfg names `LiveSpec`, the constants, `TypeOK`, `Mutex` and `NoStarvation`.

### 10-mx hint 1

In the safety trace, the second process to write `turn` writes its own name, and that lets it in while the first process is already inside. What should a process write to `turn` when both want the critical section?

### 10-mx hint 2

The point of `turn` is politeness: when both want in, the last one to write `turn` should be the one that waits. The module already defines an operator for "the other process".

### 10-mx hint 3

The value `SetTurn(p)` writes is the one thing to change: a polite process hands the turn away rather than taking it. When the other process next writes `turn`, it hands the turn to the waiter, and from then on the waiter's `Enter` stays enabled until it happens, which is why weak fairness is enough.

### 10-review hint 1

Read the lasso. Is it a stutter, like the teammate's first counterexample, or a loop of real steps? In the loop, which region's batch is pending in every state?

### 10-review hint 2

The fairness line is one condition about one action: "forward from some queue". Which behaviors satisfy that while one particular queue is never served? Lesson 10-02's last fold is about exactly this.

### 10-review hint 3

The fix is not a different kind of fairness. It is where the quantifier over regions sits relative to `WF_vars`: ask which placement gives each region a promise of its own. Leave `Enqueue` without fairness.

### 10-ai1 hint 1

The assistant's own cfg is the one to run. Read its lasso: in which states of the loop is the section free?

### 10-ai1 hint 2

The waiting train's `Enter` is disabled once per round, while the other train is on the section, and enabled in between. Weak fairness asks for continuous enabling. Lesson 10-03 is the fix.

### 10-ai1 hint 3

Only the conjunct on entering changes, and it needs the hypothesis from lesson 10-03; leave the one on leaving as it is, and `Arrive` unfair. If `MCSingleTrack.cfg` fails, you assumed something about arrivals.

### 10-ai2 hint 1

For each fairness conjunct in `Spec`, write who would have to keep the promise. Two of the five are about clients, not the scheduler.

### 10-ai2 hint 2

The brief describes a preemptive scheduler. Which of the five actions does it perform, and which kind of fairness does the scheduler's promise in lesson 10-05's table give them? It promises nothing about the clients.

### 10-ai2 hint 3

Three conjuncts of one kind, one per action the scheduler performs. If `MCPriorityScheduler.floor.cfg` fails, you dropped one. In the new lasso, `RunLow` is enabled only between a `Finish` and the high client's next `SubmitHigh`.

### 10-ai3 hint 1

Sort the message's sentences into three piles: confirmed by TLC, added by `./tla` (coverage and the witness), and arguments. The argument about the head of the queue is the one to test by reading.

### 10-ai3 hint 2

List every action that changes `queue` or `lock`. Which of them can remove the head, or make the lock busy, while the head waits at a free lock?

### 10-ai3 hint 3

Only the head's own `Acquire` removes it, and only `Acquire` sets the lock, so the head's `Acquire` is enabled continuously once the lock is free: weak fairness is enough. Among the mutants, two survivors are redundant guards, and the dropped `Next` disjuncts are caught by coverage, the witness or deadlock checking, not by the properties.

### 10-gate hint 1

Write `TypeOK`, `Init`, `Submit`, `Finish`, `GoOffline` and `GoOnline` first, with the cfg, and run it after each. Then `Grant` and `Skip`, which both need a free printer and differ in whether the desk whose turn it is has a job queued; only one of them also needs the printer online. Write `Liveness` before any fairness, and watch it fail.

### 10-gate hint 2

Run `Liveness` with no fairness and read the lasso. Then work one lasso at a time: for each action that would end the loop, ask whether it is enabled in every state of the loop, in some, or in none. Every, some and none each point at a different answer, and lesson 10-03's IN YOUR EDITOR says which. Add one conjunct, rerun, and read the next lasso.

### 10-gate hint 3

`Safety` relates two variables, `printing` and `turn`, and only matters while something is printing. `Liveness` is about every desk, and about `waiting` and `printing`; lesson 10-01's leads-to is the shape. Weak fairness is not enough everywhere: one action is enabled and disabled again by the printer going offline and online, and the printer coming back is infrastructure that needs a promise of its own.

### 10-gate-twin hint 1

Write `TypeOK`, `Init`, `Arrive`, `Unplug`, `PowerCut` and `PowerBack` first, with the cfg, and run it after each. Then `Plug` and `Pass`, which both need a free charger and differ in whether the car whose turn it is is asking; only one of them also needs power. Write `Liveness` before any fairness, and watch it fail.

### 10-gate-twin hint 2

Run `Liveness` with no fairness and read the lasso. Then work one lasso at a time: for each action that would end the loop, ask whether it is enabled in every state of the loop, in some, or in none. Every, some and none each point at a different answer, and lesson 10-03's IN YOUR EDITOR says which. Add one conjunct, rerun, and read the next lasso.

### 10-gate-twin hint 3

`Safety` relates two variables, `charging` and `turn`, and only matters while something is charging. `Liveness` is about every bay, and about `queued` and `charging`; lesson 10-01's leads-to is the shape. Weak fairness is not enough everywhere: one action is enabled and disabled again by the power going off and on, and the power coming back is infrastructure that needs a promise of its own.

### 10-01 check your explanation

**A good answer:** "My `HostileNext` lets `B` ask, then allows only `A`'s steps while `B` waits. It is a legal behavior of `WFNextSpec` because `A` can always move, so the system never stops while a step is possible; and `B` starves because no allowed step is `Acquire(B)`. It relies on `WF_vars(Next)` being the only fairness: weak fairness on `B`'s own `Acquire` would not be broken by this strategy, but strong fairness on it would. TLC checked two processes; it did not check that any real scheduler plays this way, only that one could."

**A weak answer:** "I made `B` wait and the check passed." It does not say why the strategy is legal under the no-stopping rule, or which fairness assumption would defeat it.

### 10-02 check your explanation

**A good answer:** "`HandWF(act)` says: if `<<act>>_vars` is enabled at every moment from some point on, it happens infinitely often. The cfgs show that `HandSpec` and `WFSpec` allow the same behaviors of `FairLock`, and so do `HandNextSpec` and `WFNextSpec`. The angle brackets matter: without them a stuttering step counts as taking `Next \/ UNCHANGED vars`, and `MCFairLock.next.cfg` fails. On `Acquire` and `Release` alone TLC could not tell, because every one of those steps changes `pc`. TLC compared the operators only on this two-process lock, not on every spec."

**A weak answer:** "I wrote the definition from the lesson and all the cfgs passed." It does not explain the definition, or say what each pair of cfgs shows that one direction alone does not.

### 10-03 check your explanation

**A good answer:** "Weak fairness failed because a waiting philosopher's next pick-up is enabled whenever its fork is on the table and disabled whenever a neighbour holds it: infinitely often, never continuously. Strong fairness on `TakeFirst` and `TakeSecond` forces those pick-ups; `PutDown` stays weak because an eating philosopher can always put down. Nothing forces anyone to get hungry, and the ceiling cfg checks that. The pass assumes something like a waiter who remembers who has been waiting; no ordinary scheduler gives strong fairness."

**A weak answer:** "WF wasn't enough so I used SF." It does not say why weak fairness failed, which actions needed the change, or what the strong fairness assumes about the table.

### 10-04 check your explanation

**A good answer:** "Under weak fairness on `Acquire` and `Release`, the scheduler's promise and still an assumption, `B` starves: `A` keeps asking again, and `B`'s polite `Acquire` is enabled only in the moments when `A` is idle. `SFSpec` hid that by assuming strong fairness on `B`'s `Acquire`: a scheduler that eventually runs `B`, and keeps doing so, if `B` is runnable infinitely often. Its strong fairness on `Request` forces everyone to keep asking, an assumption of its own that this pass did not need. `Progress` still holds, so the lock is used; the bug is who uses it. TLC checked one foreground process and one background job; the fix is a design change, not a conjunct."

**A weak answer:** "With WF it fails and with SF it passes, so SF is needed." It reads the stronger assumption as the answer instead of as the thing that hid the bug.

### 10-05 check your explanation

**A good answer:** "`Lose` takes the request out of flight, and `Retry` sends it again when the timer fires. `Confirmed` needs weak fairness on `Retry`, kept by a retry timer that keeps firing while the order is unconfirmed, and strong fairness on `Deliver`, kept by a network that drops requests now and then rather than every copy for ever. Weak fairness on `Deliver` fails because every loss disables it. A partner that is down for good breaks the strong fairness, and then the order is never confirmed, which is the right answer. A retry budget that runs out breaks the weak fairness. TLC checked one order, with no time: a confirmation that arrives after an hour still counts."

**A weak answer:** "I added `SF_vars(Deliver)` because `WF` failed." It names the conjunct but not the mechanism behind it, or a real situation in which it is false.

**For the gate and its twin.** Grade your `Spec` comments the same way: each conjunct names a mechanism and what breaks it. Then run the self-check from the gate README. Replace each `SF_` with `WF_` in turn, and delete any fairness on the desks or cars and on going offline or cutting power; if `Liveness` still passes after a change, keep the change, because the conjunct you removed was an assumption you did not need. A conjunct with no mechanism you can name is one to delete and rerun without. A disjunction inside one condition, such as `SF_vars(Grant \/ Skip)`, is acceptable only if you can argue for each part.
