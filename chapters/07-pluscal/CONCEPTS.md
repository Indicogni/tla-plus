<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 07 · PlusCal: labels are atomicity

A recap of each lesson in plain words, for when you come back later. It is not a replacement for the lessons: they have the predictions, the runs and the derivations. The messages quoted here are the real ones, from the course's generated output on the pinned tools.

## 07-01 · Read the translation first

**The idea.** PlusCal is a small language of processes, assignments and labels, written inside a comment of a TLA+ module. A translator turns it into ordinary TLA+, written into the same file between `\* BEGIN TRANSLATION` and `\* END TRANSLATION`. TLC never sees the algorithm; it checks the translation. The translation is the chapter 06 bookkeeping, done for you:

- a variable `pc`, a function from processes to label names;
- one action per label, guarded by `pc[self] = "<label>"`, which moves `pc` on and lists every variable it leaves alone in an `UNCHANGED`;
- a local variable of a process set (`process p \in S`) becomes a function from processes to values, one copy each; a single process's local variable stays a plain variable;
- a process that runs past its last statement has `pc` equal to `"Done"`, a label nobody wrote.

One line is new: `Terminating`, a disjunct of `Next` that is enabled only when every process is `"Done"`, and that changes nothing. It adds no behavior, because `[Next]_vars` already allows steps that change nothing. It changes only what TLC's deadlock check sees: the normal end of the run now has a successor, so TLC does not report it. A process stuck halfway is not `"Done"`, so a real deadlock is still reported. Deadlock is a report about states with no `Next` successor, not part of the logic.

**A worked example (not from the exercises).** A process `process door = "door" begin Open: isOpen := TRUE; Shut: isOpen := FALSE; end process;` translates to two actions, `Open` and `Shut`, a `pc` with values `"Open"`, `"Shut"` and `"Done"`, and `Next == door \/ Terminating`, where `door == Open \/ Shut`. After `Shut`, `pc["door"] = "Done"`, and `Terminating` is the final state's only step.

**Real mistakes.**

- *Expecting PlusCal to deadlock where a hand-written spec does.* The hand-written transfers end with `deadlock reached`; the PlusCal ones, with the same cfg lines, find no violation.
- *Thinking PlusCal processes cannot deadlock.* Only the all-`"Done"` state is exempt. A process waiting for something that never comes deadlocks like anything else: the capped transfers end with `deadlock reached`, one transfer done and the other waiting at `Credit`.
- *Reading an `await` as guarding only what comes after it.* The statements of one label are one action, so an `await` anywhere in the label guards the whole step, including an assignment written before it.
- *Editing the translation by hand.* `./tla check` regenerates it on every run and overwrites the edit.

**Read more.** The PlusCal language, its translation and the `Terminating` disjunct are described in the [PlusCal manual (P-syntax)](https://lamport.azurewebsites.net/tla/p-manual.pdf), linked from [Lamport's PlusCal page](https://lamport.azurewebsites.net/tla/pluscal.html).

## 07-02 · Labels are steps

**The idea.** A step runs from one label to the next. Everything between two labels is one action, so it happens at once, and no other process can run in the middle of it. A label is a claim about the real system: "another process may get a turn here". Put one between a database read and its write, and TLC explores every run in which another process sneaks in. Leave it out, and the model promises an atomic operation the code may not have.

Inside one label the statements run in order, and the translator writes the result as one action, with each assignment as a primed equation. A right-hand side reads the current state, unless an earlier statement in the same label already assigned that variable; then the translator writes the primed value, so `L: a := a + 1; b := a;` becomes `a' = a + 1 /\ b' = a'`. PlusCal allows at most one assignment to a variable in each step (`||` is the exception), so the translator writes one `x' = ...` per variable, and asks for a label instead of combining two writes to the same variable for you.

The translator demands labels in certain places. Among the rules: on the first statement of a process, on every `while` (the loop jumps back to its test, and `pc` needs a value for "at the test"), after a `goto`, after a `call` or `return` (procedures, not used in this chapter), on a statement following an `if` or `either` that contains a label, and between two assignments to the same variable. Leaving a `while` is a step of that loop's label.

**A worked example.** A cache refresh, `Fetch: tmp := db; Store: cache := tmp;`, is two steps. Between them another process can change `db`, and the cache stores a stale value. Merged as `Refresh: cache := db;`, it is one step, and that staleness disappears from the model, whether or not it disappears from the code.

**Real mistakes.**

- *Counting statements instead of labels, or forgetting the loop's exit step.* The step count of a run is arithmetic on labels.
- *A loop without a label.* In an algorithm with processes, or one where you wrote any label, the translator refuses before SANY runs: `PlusCal: -- Missing label at the following location`, followed by the line and column.
- *Reading the interleavings tree as the state space.* Many runs end in the same state, and TLC stores each state once.

**Read more.** The label rules are in the [PlusCal manual (P-syntax)](https://lamport.azurewebsites.net/tla/p-manual.pdf), in its section on labels.

## 07-03 · Processes, await, either, with

**The idea.** Every PlusCal construct translates into a formula you already know. There is no new meaning, only shorthand.

- `process p \in S` gives one copy per element of `S`, named `self`, and puts `\E self \in S : p(self)` into `Next`. `process p = "name"` is a single process.
- `await P` is one more conjunct, `P`, evaluated after any earlier assignments in the same label, so it may mention primed values. While `P` is false the label's action is not enabled: the process takes no step at all. It does not spin.
- `either A or B end either` is `\/` between the branches, inside one action.
- `with x \in S do ... end with` is `\E x \in S :` around the body. TLC tries every `x`, one successor each. If `S` is empty, there is no step, like a false `await`.

`./tla`'s coverage line counts actions, which in PlusCal are labels. A branch of an `either`, or a value a `with` never picks, is not an action, so full coverage says every label ran, not every path through it. TLC's raw log also counts each expression, and a dead branch's lines show 0 there, but nothing turns that 0 into a failure. A witness that needs the branch is the check that fails.

**A worked example.** A vending process: `Serve: either await stock > 0; stock := stock - 1; or await stock = 0; refunds := refunds + 1; end either;`. One action, two branches. If a typo made the refund branch's guard `stock < 0`, coverage would still report `Serve` fired, and a witness such as `refunds > 0` would come back not reached. A deadlock report may catch it too, but only if some customer reaches `Serve` after the stock runs out.

**Real mistakes.**

- *Picturing `await` as a busy loop.* There are no extra steps; there is a missing step.
- *Trusting coverage to see inside an action.* The broken courier's run ends `coverage: all 3 actions fired` while its return branch never runs.
- *A `with` over a set that is too big.* The host stand's starter seats a party at a taken table, and TLC reports the invariant violated.

**Read more.** `await`, `either`, `with` and processes are each defined, with their translations, in the [PlusCal manual (P-syntax)](https://lamport.azurewebsites.net/tla/p-manual.pdf). Peterson's algorithm is from G. L. Peterson, "Myths about the mutual exclusion problem", *Information Processing Letters* 12(3), 1981.

## 07-04 · Move a label, change the bugs

**The idea.** Labels do two jobs at once, and moving one changes both.

They decide which interleavings exist, and so which races TLC can find. One more label is necessary for a race but not enough. The question at every label is: what can the other process see here, and will it act on it? A *check-then-act* race needs a decision whose result is not yet recorded when another process looks. A label placed after the decision is recorded only delays the rest.

They also decide which intermediate states exist, and so which invariants hold. An invariant is checked in every reachable state, including states where a process is between two of its labels. A claim that is meant only "between operations" has to say so: weaken it (`printed <= sold`), or guard it (when nobody is at `Print`, `sold = printed`).

Too few labels, and the model hides races the code has. Too many, and it claims interruptions the code cannot suffer. The right place for a label is wherever the real system can be interrupted: a database call, a message, a lock released.

**A worked example.** A seat booking, `Look: if free > 0 then Book: free := free - 1; end if;`, races: two clients can both see the last seat at `Look`. Move the label, `Look: if free > 0 then free := free - 1; Email: sent := sent + 1; end if;`, and the race is gone, because the seat is taken in the same step as the check. An invariant `sent = Seats - free` now fails between the two steps, and `sent <= Seats - free` holds.

**Real mistakes.**

- *Counting labels instead of asking what is visible between them.* The box office's version B oversells (`violation NoOversell`); version C, with as many labels, does not.
- *Stating an "at rest" claim as an invariant.* `Matched` fails right after one seller's first step: `invariant Matched violated`.
- *A model too small to show the race.* With as many seats as sellers, B passes.

**Read more.** The PlusCal manual's discussion of labels and atomicity, in the [PlusCal manual (P-syntax)](https://lamport.azurewebsites.net/tla/p-manual.pdf).

## 07-05 · Producer and consumer

**The idea.** A bounded buffer is a producer and a consumer sharing a queue with a fixed number of slots. Its whole protocol is two `await`s: the producer waits for a free slot, and the consumer waits for an item. One invariant (never more items than slots) checks the first. The second protects an expression: without it, the consumer evaluates `Head` of an empty sequence. A third check, that items come out in order with none skipped, doubled or reordered, is one state predicate over the output; a lost last item shows up only as a deadlock or a witness not reached.

Two endings go wrong in instructive ways. `Terminating` is one disjunct for the whole algorithm. When a process's whole body is a `while TRUE` loop, the translator leaves `Terminating` out, since that process can never be `"Done"`. With such a consumer, when the producer stops, nothing is enabled, and TLC reports a deadlock. That is the model's story ending before the system's. The honest fixes are to make the consumer stop after the last item, to bound the model another way, or to turn deadlock checking off with a comment that names the stuck state you expect and admits what else the switch hides.

A missing guard is not a violation. TLC cannot compute the next state, so it stops with an error and a location.

**A worked example.** A print queue with one slot: the spooler awaits `Len(q) < 1` before appending a job, and the printer awaits `Len(q) > 0` before taking the head. Each await is a conjunct of its label's action. Delete the printer's, and the first printer step, in the initial state, asks for the head of an empty queue.

**Real mistakes.**

- *A forever-consumer with a stopping producer.* `BoundedBufferForever` ends `deadlock reached`.
- *Deleting an `await` that protects an expression.* `BoundedBufferNoWait` stops with `TLC error: Attempted to apply Head to the empty sequence.`, and a location.
- *A too-strict `await`.* It passes every invariant and leaves a witness such as "the buffer was full once" not reached.

**Read more.** The [PlusCal manual (P-syntax)](https://lamport.azurewebsites.net/tla/p-manual.pdf) on processes and `await`; how TLC checks for deadlock in [*Specifying Systems*, chapter 14, "The TLC Model Checker"](https://lamport.azurewebsites.net/tla/book.html).
