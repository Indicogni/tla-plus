<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 10 · Fairness, derived

A recap of each lesson in plain words, for when you come back later. It is not a replacement for the lessons: they have the predictions, the runs and the derivations. The messages quoted here are the real ones, from the course's generated output on the pinned tools.

## 10-01 · Be the scheduler

**The idea.** `Init /\ [][Next]_vars` says what each step may do. It says nothing about whether steps keep coming. So every spec of that shape allows behaviors that take a few steps and then stutter for ever, and any liveness property that needs some step to happen fails on one of them. To rule such behaviors out you conjoin a *fairness* condition: a formula about the infinite behavior as a whole.

The useful way to find the right condition is to play a hostile scheduler. You choose every step, and you try to break the liveness property. Your first weapon is stopping. Take it away with `WF_vars(Next)`, "if some step stays possible, such steps keep happening, infinitely often", and you still have a second weapon: favouritism. You keep choosing other processes' steps, and the victim's step never comes. `WF_vars(Next)` promises progress for the system as a whole, never for one process.

`P ~> Q` is read "P leads to Q": whenever `P` holds, `Q` holds then or later. "Every waiting process eventually gets the lock" is `\A p : (pc[p] = "waiting") ~> (pc[p] = "cs")`.

**A worked example (not from the exercises).** A print server has two queues, one per floor. Under `WF_vars(Next)` the server never idles while either queue has jobs. A hostile scheduler can still serve the ground floor for ever, provided the ground floor keeps sending jobs. The server is busy at every moment, and the first floor's jobs never print. That is favouritism, and only a condition about each queue's own step can rule it out.

**Real mistakes.**

- *Reading "possible" as "will happen".* With no fairness, `FairLock.live.cfg` reports `trace of {{fact 10-fairness/specs/FairLock.live trace_states}} states, then stuttering forever`, and TLC adds its own hint: `The stuttering counterexample above may be caused by the absence of a fairness constraint`.
- *Reading "never stops" as "live".* Under `WFNextSpec`, `FairLock.wfnext.live.cfg` reports a lasso of {{fact 10-fairness/specs/FairLock.wfnext.live trace_states}} states: every step in the loop is real, and one process waits through all of them.
- *Owing something to idle processes.* `NoStarvation` speaks only about a process while it waits. A process that never asks is owed nothing.

**Read more.** Liveness and fairness in TLA+: [*Specifying Systems*, chapter 8, "Liveness and Fairness"](https://lamport.azurewebsites.net/tla/book.html).

## 10-02 · Weak fairness from a starvation trace

**The idea.** A fairness rule can only demand a step that is possible. Three words make "possible and not taken" precise:

- *Possible:* `ENABLED A` is a state predicate, true when some step from the state satisfies `A`.
- *Taken, for real:* `<<A>>_v` is an `A` step that changes `v`. Stuttering does not count.
- *At every moment from some point on:* `<>[]`, read "eventually always". This is what "continuously" means.

Together: `WF_v(A) == <>[](ENABLED <<A>>_v) => []<><<A>>_v`. If an `A` step is continuously possible, such steps happen infinitely often. An equivalent reading: either `A` is disabled infinitely often, or it is taken infinitely often.

Where the quantifier sits matters. `\A p : WF_vars(Acquire(p))` gives each process its own promise. `WF_vars(\E p : Acquire(p))` is met when *some* process keeps acquiring.

**A worked example.** A washing machine's door lock may release only when the drum has stopped. "The door is eventually unlocked once the cycle ends" needs `WF` on `Unlock`: after the cycle ends, unlocking stays possible until it happens, so it is enabled continuously. If a child kept pressing "start" and each press relocked the door for a moment, `Unlock` would be disabled infinitely often, and `WF` would no longer help.

**Real mistakes.**

- *Expecting `WF` on every `Acquire` to end starvation.* `FairLock.wfstarve.live.cfg` reports a lasso of {{fact 10-fairness/specs/FairLock.wfstarve.live trace_states}} states: the waiting process's `Acquire` is disabled once per round, so weak fairness asks nothing of it.
- *Putting fairness on the people.* A lift with fairness on `Call` passes because people are forced to press buttons. The car's actions get fairness; the buttons do not.
- *Putting the quantifier inside `WF`.* `WF_vars(\E p : Acquire(p))` promises progress for the system, not for each process: it is met while one process keeps acquiring and another waits with its `Acquire` enabled.
- *Writing `<>` where the definition has `[]<>`.* `<>[](ENABLED <<A>>_v) => <><<A>>_v` is a weaker formula than `WF_v(A)`: one step would satisfy it, and the action could then stay possible for ever without happening again. TLC does not get as far as comparing the two. `TypoWF.cfg` in `specs/` checks such a formula, and TLC stops with `Temporal formulas containing actions must be of forms <>[]A or []<>A.` An action inside a temporal formula has to sit directly under `[]<>` or `<>[]`.

**Read more.** [*Specifying Systems*, chapter 8](https://lamport.azurewebsites.net/tla/book.html), the section on weak fairness, where `WF` and `ENABLED` are defined.

## 10-03 · When WF is not enough

**The idea.** Some actions *flicker*: enabled, disabled, enabled again, for ever. A waiting process's `Acquire` flickers whenever another process keeps taking the lock. Weak fairness needs continuous enabling, so it says nothing about a flickering action. Strong fairness asks only for infinitely-often enabling:

`SF_v(A) == []<>(ENABLED <<A>>_v) => []<><<A>>_v`.

The two definitions differ only in the hypothesis: `<>[]` for weak, `[]<>` for strong. Strong fairness implies weak fairness, never the reverse. TLC can check that: with `SPECIFICATION SFSpec` and `PROPERTY WFSpec`, `FairLock.sfwf.cfg` reports `no violation found in {{fact 10-fairness/specs/FairLock.sfwf distinct}} distinct states`; swap them, and `FairLock.wfsf.cfg` reports `temporal property SFSpec violated`.

Fairness changes which infinite paths through the graph count as behaviors. It does not change the graph. `FairLock` reports the same number of distinct states with no fairness ({{fact 10-fairness/specs/FairLock.live distinct}}), weak fairness ({{fact 10-fairness/specs/FairLock.wf.live distinct}}) and strong fairness ({{fact 10-fairness/specs/FairLock.sf.live distinct}}).

**A worked example.** A bicycle-sharing dock has one free slot, and riders from two directions want it. A rider waiting from the north can dock whenever the slot is empty; riders from the south keep taking it and leaving. The north rider's `Dock` flickers. Weak fairness lets the north rider circle for ever. Strong fairness would not, but only a mechanism, such as a reservation queue, makes strong fairness true of the real dock.

**Real mistakes.**

- *Picking `SF` before reading the `WF` counterexample.* Find the lasso under `WF` first. If the action is enabled in some loop states and disabled in others, `SF` on it rules out that loop; rerun, because there may be others. If it is disabled in every loop state, fairness on that action cannot help: find the action that keeps it disabled, such as the holder's `Release`, and ask whether that one deserves fairness. Only if no honest fairness breaks the loop is the design wrong.
- *Strengthening one action and stopping.* On the philosophers' table, `DiningPhilosophers.wf.live.cfg` reports a lasso of {{fact 10-fairness/specs/DiningPhilosophers.wf.live trace_states}} states, and the fix needs strong fairness on both fork pick-ups.
- *Believing strong fairness is free.* It is a promise about the scheduler, and most schedulers are not designed to make it.

**Read more.** [*Specifying Systems*, chapter 8](https://lamport.azurewebsites.net/tla/book.html), the section on strong fairness.

## 10-04 · Fairness hides liveness bugs, never safety bugs

**The idea.** Every fairness condition says "if this keeps being possible, it eventually happens". Placed on subactions of `Next`, actions whose every step is a `Next` step, it adds demands about the infinite tail of a behavior and never removes a step. A safety violation is a finite prefix ending in a bad state. When fairness is placed on subactions of `Next`, any finite prefix the spec allows can be continued in a way that meets every fairness condition. Such a spec is called *machine closed*. So fairness on subactions of `Next` cannot hide a safety bug, and TLC does not even use fairness when it checks invariants.

Fairness can hide a liveness bug. Strong fairness on a lock's `Acquire`, or any fairness on what users do, can make a liveness property pass because the spec assumes the problem away. And fairness on an action that is *not* in `Next` can break machine closure: it can forbid finite prefixes, so a broken spec passes vacuously, and an invariant can be reported violated in a state no behavior reaches.

So sort every action into one of three groups before you give it fairness. **Your components**, such as the lock, the scheduler or a retry loop: fairness allowed, with the mechanism named. **Infrastructure**, such as the network, timers, the operating system or the power supply: fairness allowed only with a named mechanism and the thing that breaks it. **Users and clients**, anyone who decides whether to ask: never.

**A worked example.** A job queue drops a job when two workers claim it at once. A teammate adds strong fairness to every action, and the invariant "no job is lost" still fails, with the same trace, because the two simultaneous claims are a finite prefix that a fair scheduler can produce.

**Real mistakes.**

- *Fixing a safety bug with fairness.* `SloppyPhilosophers.sf.cfg` reports `invariant EatersHoldForks violated; trace has {{fact 10-fairness/specs/SloppyPhilosophers.sf trace_states}} states ({{fact 10-fairness/specs/SloppyPhilosophers.sf trace_steps}} steps); {{fact 10-fairness/specs/SloppyPhilosophers.sf distinct}} distinct states`, exactly what `SloppyPhilosophers.cfg` reports with no fairness.
- *Fairness on the environment.* Under strong fairness on `GetHungry`, `DiningPhilosophers.hunger.live.cfg` reports `no violation found` for "every philosopher is hungry infinitely often". The spec now forces people to be hungry.
- *Fairness on an action that fell out of `Next`.* `LostAcquire.masked.live.cfg` reports `no violation found in {{fact 10-fairness/specs/LostAcquire.masked.live distinct}} distinct states`, and `./tla` marks it `coverage-gap Release`. With deadlock checking on, `LostAcquire.live.cfg` reports `deadlock reached`. And `LostAcquire.inv.cfg` reports `invariant ANeverWaits violated`, for a state that the spec's fairness rules out.

**Read more.** Machine closure is discussed in [*Specifying Systems*, chapter 8](https://lamport.azurewebsites.net/tla/book.html), in its review of temporal logic. Leslie Lamport, *Fairness and Hyperfairness*, Distributed Computing 13(4), 2000, defines it precisely.

## 10-05 · Where fairness comes from

**The idea.** Every fairness conjunct is a promise about the running system, and each needs a mechanism that keeps it:

- weak fairness on a thread's own step: a preemptive time-slicing scheduler without strict priorities, which is designed to give it;
- weak fairness on a retry: a timer that keeps firing while the work is undone;
- strong fairness on receiving a resent message: a network that drops copies at random, not all of them for ever (random loss makes delivery happen with probability 1; strong fairness is how the spec records it as certain);
- strong fairness on a lock's `Acquire`: nothing in a plain lock; a queue makes weak fairness enough;
- any fairness on what users, clients or callers do: nobody.

Loss in a set network is free until fairness arrives: weak fairness on `Receive` forces every message that stays in the set to be received. To keep loss under fairness, add an explicit `Lose` action that removes the message. Then `Receive` flickers (each retry enables it, each loss disables it) and strong fairness on `Receive`, with retries, is what makes delivery live.

In PlusCal, fairness goes on the process line: `fair process` is weak fairness on the whole process, `fair+ process` is strong fairness, and a plain `process` may stop for good.

**A worked example.** A phone app syncs notes to a server. "Every note is eventually on the server" needs weak fairness on the app's retry (a background timer that keeps firing) and strong fairness on the server receiving a resent note (a mobile network that does not drop every attempt for ever). A phone left in a lift shaft for good breaks the second; an operating system that kills background apps breaks the first. Both belong in the design document.

**Real mistakes.**

- *Making the network reliable by accident.* With no `Lose` action, `SilentLossBoard.wf.live.cfg` reports `no violation found in {{fact 10-fairness/specs/SilentLossBoard.wf.live distinct}} distinct states`: weak fairness on `Receive` delivered every claim.
- *Weak fairness on a flickering receive.* `TaskBoard.wf.live.cfg` reports `temporal property EventuallyClaimed violated` with a lasso of {{fact 10-fairness/specs/TaskBoard.wf.live trace_states}} states: the network loses each claim as soon as it is resent.
- *Reading "no fairness" as "never runs".* `TaskBoardPlusCal.live.cfg` reports `no violation found in {{fact 10-fairness/specs/TaskBoardPlusCal.live distinct}} distinct states`, and its network process, which has no fairness, still fires.

**Read more.** The PlusCal manual's section on fairness, on [Lamport's PlusCal page](https://lamport.azurewebsites.net/tla/p-manual.pdf); [*Specifying Systems*, chapter 8](https://lamport.azurewebsites.net/tla/book.html).
