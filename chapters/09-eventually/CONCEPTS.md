<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 09 · Eventually

A recap of each lesson in plain words, for when you come back later. It is not a replacement for the lessons: they have the predictions, the runs and the derivations. The messages quoted here are the real ones, from the course's generated output on the pinned tools.

## 09-01 · The prefix judge

**The idea.** A property is a set of behaviors, and behaviors are infinite. Imagine a judge who sees only a finite prefix of a behavior and must convict it of breaking the property. For some properties the judge can always convict when there is a crime: the bad thing happens at some finite position, and nothing after it can undo it. Those are **safety** properties: "something bad never happens". For others the judge can never convict: any finite prefix might be followed by the good thing in the next state. Those are **liveness** properties: "something good eventually happens". Every property is the intersection of one safety property and one liveness property.

Every invariant is a safety property, which is why TLC's trace for an invariant stops at the bad state. Every liveness counterexample TLC prints is a lasso, a stem and then a loop; a stutter is a loop of one unchanged state. A deadline turns liveness into safety: "answered within three changes of state" can be refuted by three changes of state with no answer.

**A worked example (not from the exercises).** A payment service promises: "every payment is settled exactly once". Split it. Safety: a payment is never settled twice, and never settled before it is made. Liveness: every payment made is settled, sooner or later. The first can be checked with invariants. The second needs `PROPERTY` and an assumption about the service, and a check of the first alone says nothing about it.

**Real mistakes.**

- *Reading a timeout as "never".* Five quiet states do not show that a response will never come.
- *Calling a bounded deadline liveness.* It is safety; once the spec counts the changes since the request, an invariant checks it.
- *Trusting a full-coverage safety pass on a liveness bug.* `StuckLight.cfg` reports `no violation found` with every action fired, for a light that never gives east-west a green.

**Read more.** Bowen Alpern and Fred B. Schneider, *Defining Liveness*, Information Processing Letters 21(4), 1985, where the formal definition of liveness and the decomposition come from; the terms safety and liveness are from Leslie Lamport, "Proving the Correctness of Multiprocess Programs", *IEEE Transactions on Software Engineering*, 1977. Liveness in TLA+ is introduced in [*Specifying Systems*, chapter 8, "Liveness and Fairness"](https://lamport.azurewebsites.net/tla/book.html).

## 09-02 · Operators on lassos

**The idea.** `[]P` is read "always P"; `<>P` "eventually P"; `P ~> Q` "P leads to Q", short for `[](P => <>Q)`. Combinations do most of the work: `[]<>P`, "always eventually", means P again and again; `<>[]P`, "eventually always", means P for ever from some point on. On a lasso (a stem, then a loop that repeats for ever) each is a question about where P holds: `[]P` everywhere, `<>P` somewhere, `[]<>P` somewhere in the loop, `<>[]P` everywhere in the loop. The stem matters to `[]`, `<>`, `~>` and a bare state predicate (which speaks of the first state alone), and not to `[]<>` or `<>[]`. `P ~> Q` needs every P state to have a Q state at or after it; a P in the loop comes round again, so it needs a Q in the loop, while a P in the stem can be answered anywhere later. These six readings, together with the definition `<>P == ~[]~P`, are all you need to predict the verdicts in this lesson.

**A worked example.** A washing machine on a shop-window demo program runs a stem (fill, wash, rinse) and then loops spin, pause, spin, pause for ever. "The drum spins again and again" is `[]<>Spinning`, true: spin is in the loop. "The drum eventually keeps spinning" is `<>[]Spinning`, false: pause is in the loop too. "The door is locked throughout" is `[]Locked`, false if the door is unlocked while the machine fills.

**Real mistakes.**

- *Swapping `<>[]` and `[]<>`.* The lighthouse's `SettlesOnNorth` fails with a lasso of {{fact 09-eventually/specs/Lighthouse.settles-on-north trace_states}} states, although north keeps coming back.
- *Expecting a temporal operator to make a property liveness.* `PROPERTY AlwaysOn`, with `AlwaysOn == []On`, is safety. TLC checks it as an invariant and says `Invariant On is violated by the initial state`.
- *Forgetting the stem.* `<>[]On` holds although the lamp starts off.

**Read more.** The temporal operators and their meaning on behaviors: [*Specifying Systems*, chapter 8](https://lamport.azurewebsites.net/tla/book.html), section 8.1, "Temporal Formulas".

## 09-03 · Why TLC shows you a lasso

**The idea.** A finite state graph has finitely many states, so any infinite behavior in it revisits a state. That alone does not make a counterexample, because looping the first cycle may produce a behavior that satisfies the property. TLC pairs each state with a node of a tableau, a small graph built from the negated property, and looks for a reachable cycle that breaks the property and respects fairness; such a cycle exists whenever any violation does. It prints the path to the cycle and one turn of it. Read a lasso from the loop: a loop of real steps is what happens for ever, so start there.

From this chapter on, invariants go in `<Module>.cfg`, with deadlock checking on, and temporal properties in `<Module>.live.cfg`, where the spec has any. A temporal formula after `INVARIANT` is an error. A state predicate after `PROPERTY` is checked in the initial state only, and `P => <>Q` asks about P only in the first state: it says "if P holds initially, Q holds at some point".

**A worked example.** A job scheduler always runs the shortest waiting job first. A liveness check of "every job eventually runs" fails with a lasso whose loop runs short jobs that keep arriving, while one long job waits in every state of the loop. The stem only shows how the long job got into the queue.

**Real mistakes.**

- *A state predicate under `PROPERTY`.* TLC reports no violation and warns: "The formula AllAnswered is a state-level formula, but it was used as a PROPERTY (or PROPERTIES), where a temporal formula is typically expected. State-level formulas used as PROPERTY or PROPERTIES are only checked in the initial state. …"
- *A leads-to written without its `[]`.* `Waiting(Floors) => <>~Waiting(Floors)` passes on a lift that starves the top floor, with no warning.
- *A liveness formula under `INVARIANT`.* TLC stops: "The invariant ToastPops is not a state predicate (one with no primes or temporal operators)."

**Read more.** How TLC checks temporal properties, and the kinds of formula it accepts in a cfg: [*Specifying Systems*, chapter 14, "The TLC Model Checker"](https://lamport.azurewebsites.net/tla/book.html).

## 09-04 · Doing nothing is legal

**The idea.** `[][Next]_vars` allows stuttering steps, so every behavior of `Init /\ [][Next]_vars` may stop at any point and repeat its state for ever. Such a spec satisfies a liveness property only if every behavior that stops for good satisfies it, including the one that never leaves its initial state. Liveness needs an assumption, written into `Spec`, about what the world does. The plainest is `WF_vars(Next)`, read "weak fairness of Next": the system does not stop while a step that changes something stays possible. With it, a behavior may still stutter for ever, but only where no real step is possible. Fairness (weak or strong fairness on actions of `Next`, the only kind this course writes) does not change which states are reachable, so it cannot change a safety verdict; it only removes infinite behaviors that stop too early. An assumption is a claim about the world, and a reviewer should be able to disagree with it. When a liveness check fails with a stutter, look at the last state: if a real step is possible there, an assumption is missing. Read `WF_vars(Next)` before you defend it: it covers every action in `Next`, including the environment's, so it can also force a user to act.

**A worked example.** A spec of a print spooler with no fairness fails "every job is eventually printed" with a trace that stops with a job in the queue and the printer idle. Adding fairness fixes the check. Whether it fixes the system depends on whether the real spooler's thread eventually runs while it has work: a claim about your scheduler that someone has to be able to defend, and false if a higher priority can starve the spooler or an administrator can pause it.

**Real mistakes.**

- *Reading "enabled" as "taken".* `BoundedBuffer`'s `EventuallyDone` fails with a trace of {{fact 09-eventually/specs/BoundedBuffer.nofair trace_states}} states whose summary line ends `then stuttering forever`, although a step is possible in the last state.
- *Waiting for TLC's hint.* On some runs TLC warns that "The stuttering counterexample above may be caused by the absence of a fairness constraint"; on the buffer's run it does not.
- *Thinking fairness is only about many processes.* It constrains infinite behaviors of any spec.

**Read more.** Weak and strong fairness, and why a spec needs them for liveness: [*Specifying Systems*, chapter 8](https://lamport.azurewebsites.net/tla/book.html), starting at section 8.4, "Weak Fairness". Chapter 10 of this course derives them.

## 09-05 · Deadlock, termination, liveness

**The idea.** Three different things. A **deadlock** is a TLC report: a reachable state with no `Next` step. **Termination** is a design intent: the system reached its final state and does nothing more, which in TLA+ means stuttering there for ever. **Liveness** is a property you write. TLC cannot tell an intended end from a stuck one, so it reports both as deadlocks, until the spec says where stopping is allowed with a guarded disjunct, `Finished == Done /\ UNCHANGED vars`. PlusCal's translator writes the same disjunct and calls it `Terminating`.

None of the three implies another. A spec can deadlock and be live (it stops at the goal), or never deadlock and not be live (it loops for ever short of the goal, a livelock). TLC stops at the first deadlock it meets while exploring; on the course's `StuckBuffer`, that is before it judges the liveness property.

A liveness trace that ends in a stutter has three readings. A real step is possible in the last state: an assumption is missing. No real step is possible and the work is not done: a deadlock that something silenced. The system rests where a guarded `Finished` allows: it terminated, and the property wanted something it never got, so look in the stem.

**A worked example.** A file copier with retries: each failed chunk is retried. With a guarded `Finished`, the safety cfg passes and reports no deadlock. If retries are unlimited, the liveness cfg fails with a loop of copy and fail: no deadlock, no progress. If a retry counter can overflow into a state with no step, the safety cfg reports a deadlock, and the trace shows where. Three runs, three different answers, and none of them implies the others.

**Real mistakes.**

- *Calling every deadlock a bug.* `HaltingBuffer` reports `deadlock reached` after a trace of {{fact 09-eventually/specs/HaltingBuffer trace_states}} states, and its last state is the end of a perfect batch.
- *Silencing the report with an unguarded `Finished`.* `UNCHANGED vars` alone is a `Next` step everywhere, so no deadlock is ever reported again.
- *Taking "no deadlock" as progress.* `FussyBuffer` never deadlocks, and its `EventuallyDone` fails with a lasso of {{fact 09-eventually/specs/FussyBuffer.live trace_states}} states whose loop takes an item and returns it.

**Read more.** Termination as stuttering, and the deadlock check: [*Specifying Systems*, chapter 14](https://lamport.azurewebsites.net/tla/book.html), on what TLC checks by default.
