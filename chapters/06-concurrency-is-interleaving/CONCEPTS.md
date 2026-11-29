<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 06 · Concurrency is interleaving

A recap of each lesson in plain words, for when you come back later. It is not a replacement for the lessons: they have the predictions, the runs and the derivations. The messages quoted here are the real ones, from the course's generated output on the pinned tools.

## 06-01 · Productive failure

**The idea.** Concurrent code is not code that runs "at the same time". It is code whose steps can be *interleaved*: between any two steps of one process, any other process may take none, one or many of its own. A spec says this with `\E`: `Next` is "some process takes one of its steps", and nothing fixes whose turn it is. So the spec's behaviors include every interleaving, and an invariant must hold in every state of every one.

The classic victim is *check-then-act*: test a condition on shared data, then act on the result in a separate step. The test was true when it ran. By the time of the act, another process may have made it false. The act relies on a fact about the past.

Arguments about code are usually written one process at a time, which is exactly the system in which check-then-act is safe. A trace from TLC is an argument about the system you actually have.

**A worked example (not from the exercises).** A disk-space guard: `if free >= size: write(size)`. Two writers, each with a file that fits on its own, check, both see enough space, and both write. The disk overflows, and no single writer did anything wrong.

**Real mistakes.**

- *Arguing from one thread.* "The `if` guards the write" is true of one client. `./tla` answers with `invariant NoOverbooking violated` and a trace in which both clients check before either books.
- *Thinking a race needs two steps at the same instant.* In this model every step is one client's step; nothing happens at the same instant unless the spec writes a step that does it. Bad orders are bad because of what comes between steps.
- *Trusting a stress test.* It samples orders, and the bad ones need a window a few instructions wide.

**Read more.** Leslie Lamport, [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html), chapter 2 on states, steps and behaviors, and the TLA+ home page at [lamport.azurewebsites.net/tla/tla.html](https://lamport.azurewebsites.net/tla/tla.html).

## 06-02 · Program counters by hand

**The idea.** TLA+ has no processes and no "current line". You build them. The recipe: list the shared variables; cut the code into steps, at least before every read or write of shared data; name each cut, which gives you labels; give every process a program counter, a function `pc` from processes to labels; keep every local variable that lives across a cut, as a function from processes to values; write one action per step, guarded by `pc[p]` and moving `pc[p]` on; join the actions with `\E p`.

A state is everything that decides what can happen next. That includes where each process is and what it remembers, not only the shared data. In `TaskBoard`, the state right after two workers pick the same task has an empty board, exactly like the initial state. Only `pc` and `mine` say that two claims are on their way.

Where to cut is the one real decision. A cut before every access to shared data is the safe default; two accesses in one step are a claim that the implementation makes them indivisible, which 06-03 examines. Two branches of the same line, such as "found a task" and "found nothing", become two actions with the same label, so coverage can tell you whether both happen.

**A worked example.** A cache filled on a miss: `v = cache.get(k)`; if `v` is empty, `v = load(k)` and `cache.put(k, v)`. Three labels, `"get"`, `"load"` and `"put"`, plus `"done"` for a hit. The hit and the miss are two actions with the label `"get"`. The local `v` crosses two cuts, so it becomes `v[p]`. Two processes that both miss both load, and the model shows the duplicate load that the cache was meant to prevent.

**Real mistakes.**

- *Leaving local variables out of the state.* The spec then cannot express "picked but not yet claimed", and the bug disappears from the model, not from the code.
- *Reading `pc` as "who is running".* It says where every process is; any process may take the next step.
- *A label with no step.* A missing action leaves processes stuck at its label. When no process can move, TLC reports a deadlock; `./tla` prints `deadlock reached; an initial state violates it` when nobody can take even a first step. If other processes can keep moving, the stuck one goes unreported: that is a liveness question, for chapter 09.

**Read more.** Leslie Lamport, ["The PlusCal Algorithm Language"](https://lamport.azurewebsites.net/pubs/pluscal.pdf), whose translation produces exactly this `pc` encoding; chapter 07 reads it.

## 06-03 · Atomicity is a choice

**The idea.** A step is a pair of states with nothing in between, so every action you write claims that the system does all of it indivisibly: it is *atomic*. Put a read and a write in one action and you claim nobody can act between them. That is a statement about the implementation, and it is easy to make by accident because `balance - amount` looks like one thing.

Every coarse behavior has a fine counterpart: run each coarse step's pieces back to back. So an invariant violation on the shared variables in a coarse model is real for finer code; deadlock and liveness results do not carry over that way. A pass in a coarse model is evidence only about a program whose operations really are that coarse. The rule: make each step exactly as big as the implementation's real indivisible operation. Bigger hides interleavings; smaller reports races the system rules out.

Choosing the grain means naming the mechanism that makes each step indivisible: a lock held across it, a database transaction, a hardware instruction, a promise in a library's documentation. If you cannot name one, split the step. The same line of code can be one step in one system and two in another, so the grain belongs to the system, not to the syntax.

**A worked example.** `UPDATE stock SET n = n - 1 WHERE id = 7` is one step: the database makes the statement atomic. The same decrement as `n = db.get(7); db.put(7, n - 1)` is two. Same arithmetic, different models.

**Real mistakes.**

- *Trusting a coarse pass.* `CoarseBankTransfer` reports `no violation found` with full coverage, and says nothing about code that updates a balance in two calls.
- *A split that is not a split.* A write step that computes `count + 1` from the current value re-reads the counter inside the write and hides the race again.
- *An invariant built on the corrupted variable.* If a lost update undercounts `sold`, then `sold <= Seats` can hold while the plane is overbooked.

**Read more.** Leslie Lamport, [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html), chapter 7, "Writing a Specification: Some Advice", on choosing the grain of atomicity.

## 06-04 · Mutual exclusion

**The idea.** Two processes share a resource; the code that uses it is the critical section; *mutual exclusion* means they are never both inside. With only atomic reads and writes of single words, the obvious designs fail. Attempt 1, look at the other's flag, then raise yours, is check-then-act: both look, both enter. Attempt 2, raise yours, then wait for the other's to drop, is safe but can deadlock with both flags up: its `FlagMutex.safety.cfg`, with deadlock checking off, reports `no violation found` with every action fired and the witness reached, and only the deadlock check sees the jam. Attempt 3, strict turns, is safe but makes each process wait on the other wanting in; when the turn-holder leaves for good, the other is stuck.

Peterson's algorithm combines attempts 2 and 3: raise your flag, give the turn to the other process, then wait until the other's flag is down or the turn is yours. When both want in, the one that gave the turn away last waits. The order matters: the flag must be up before the turn is given away.

**A worked example.** Two cron jobs share a report file. Each writes its own lock file, then waits until the other's lock file is gone: that is attempt 2. If both write their lock files before either checks, both wait for ever.

**Real mistakes.**

- *Stopping at safety.* Attempt 2 never lets two in, and `./tla` reports `deadlock reached` after both flags go up.
- *Swapping two writes.* Giving the turn away before raising the flag lets both processes in; the order is part of the algorithm.
- *Trusting the hardware's order.* The model assumes each write is seen at once and in program order. Most real CPUs and compilers reorder memory operations, so fences are needed.
- *Deploying a hand-made lock.* Peterson and flag files are here because they are small enough to check. In real code, use your platform's mutex or atomic instructions.

**Read more.** Gary L. Peterson, "Myths About the Mutual Exclusion Problem", *Information Processing Letters* 12(3), 1981; Edsger W. Dijkstra, "Solution of a Problem in Concurrent Programming Control", *Communications of the ACM* 8(9), 1965; Leslie Lamport, "How to Make a Multiprocessor Computer That Correctly Executes Multiprocess Programs", *IEEE Transactions on Computers* C-28(9), 1979.

## 06-05 · Deadlock as TLC reports it

**The idea.** In the logic, nothing is ever stuck. `Init /\ [][Next]_vars` allows a stuttering step in every state, so a finished run goes on stuttering for ever. Deadlock is a check TLC adds by default: it reports a reachable state in which `Next` itself is not enabled; a `Next` step that changes nothing, like `Finished`, counts as a step. TLC cannot tell a run that ended from a system that jammed, so its report is a question: did you mean the system to stop here?

Three answers. Fix the cause, if the stop is a bug. Add a `Finished` step, guarded by "every process is done" and changing nothing, so the intended end has a step and every other stuck state is still reported. Or `CHECK_DEADLOCK FALSE`, which hides every stuck state, including the real ones. The course keeps the check on and uses `Finished`. PlusCal adds such a step to its translation for you.

To read a deadlock trace, start at the last state. For each process, write where its `pc` is and what its next step is waiting for. If every process is at its end, the run finished. If the waits form a circle, each process holding what the next one needs, it is a real deadlock. If one process waits for something nobody can ever do, a step is probably missing from `Next`.

**A worked example.** Two database transactions update the same two rows in opposite orders: one updates an order and then its customer, the other the customer and then the order. Each takes a row lock and then waits for the other's. That is the circle. PostgreSQL and MySQL's InnoDB, for example, detect it at run time and abort one transaction; a model shows it to you before it happens in production.

**Real mistakes.**

- *Reading every deadlock as a bug.* `MCCoarseBankTransfer` reports `deadlock reached` in a state where both transfers are done and the books balance.
- *Reading every deadlock as an ending.* `LockedTransfer` reports the same words for two transfers frozen halfway.
- *Turning the check off.* `LockedTransfer.masked.cfg` reports `no violation found`, full coverage and a reached witness, with the deadlock still in the model.

**Read more.** Leslie Lamport, [*Specifying Systems*](https://lamport.azurewebsites.net/tla/book.html), chapter 14, "The TLC Model Checker", on what TLC checks by default.
