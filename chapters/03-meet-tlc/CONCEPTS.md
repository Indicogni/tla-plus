<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 03 · Meet TLC

A recap of each lesson in plain words, for when you come back later. It is not a replacement for the lessons: they have the predictions, the runs and the derivations. The error messages quoted here are the real ones, from the course's generated output on the pinned tools.

## 03-01 · One command

**The idea.** `./tla check` runs two programs, SANY then TLC, on two inputs, the module and the cfg. **SANY** parses the module and checks that it is well formed: every name defined, every operator given the right number of arguments, every expression at a sensible level. It never computes a state. **The cfg** supplies what the module leaves open: the values of the constants, which formula is the system, and which claims to check. A module can state what it needs of the constants with `ASSUME`, which TLC checks before any state, whether or not the cfg mentions it. **TLC** then computes the initial states and every state reachable from them by `Next` steps, storing each distinct state once, and evaluates every named invariant in every state it finds.

An *invariant* is a claim about one state that should be true in every reachable state. Because every state of every behavior is reachable, checking all reachable states covers all behaviors, even though each behavior is infinite. TLC never walks a behavior to its end; it walks the finite graph of states.

A model is the module plus one cfg. Change a constant and you have a different model, with a different graph and possibly a different verdict. That is why every result in this course is reported together with the constants it was checked under.

`SPECIFICATION Spec`, with `Spec == Init /\ [][Next]_vars`, and the pair `INIT Init` plus `NEXT Next` give the same result for an invariant check. The course uses `SPECIFICATION`, because later chapters add fairness to `Spec` and the cfg must point at the whole formula. Chapter 04 unpacks the shape.

**A worked example (not from the exercises).** A module declares `CONSTANT Seats` and never says how many. One cfg says `Seats = 2`, another `Seats = 5`. Same module, two models, two separate checks. A result about one says nothing about the other.

**Real mistakes.**

- *Expecting TLC to find what you want.* It checks only the claims the cfg names. Without `INVARIANT NeverFive`, it never looks for 5 cups.
- *A misspelt name.* SANY stops before TLC starts: "Unknown operator: `FilBig'." with the line and column.
- *A cfg with no constants.* TLC refuses: "The constant parameter Big is not assigned a value by the configuration file."

**Read more.** The cfg format, `ASSUME` and how TLC computes states are in [*Specifying Systems*, chapter 14, "The TLC Model Checker"](https://lamport.azurewebsites.net/tla/book.html), whose first section walks through a cfg (the book is free to download from that page).

## 03-02 · Your first counterexample

**The idea.** To ask "can the big jug hold 5 cups?", claim it cannot: `NeverFive == big # 5`, checked as an invariant. TLC either finds no reachable state where the claim is false, or it prints a *counterexample*: the path from an initial state to the first state where it is false. For an invariant the path is enough, because once a state breaks the claim nothing later can repair it. So TLC stops there.

Read a trace top to bottom, the way you would read a log from a system you are debugging. State 1 is an initial state. Each later state names the action that produced it, and `./tla` shows only the variables that changed. The trace is also a record of which parts of your spec fired, in order. <!-- lint-allow: number reason=numbering convention: a trace starts at state 1 -->

The course runs TLC with one worker. The search then goes strictly level by level: every state one step from the start, then every state two steps away, and so on. The first violation found is at the smallest depth, so the trace is a shortest one, and it is the same on every machine. With several workers TLC no longer promises either.

An invariant can do two jobs. `EmptyOrFull` (one jug is always empty or full) states something the design must keep true; a violation is a bug. `NeverFive` states something you suspect is false, so that TLC will show you how.

**A worked example.** A door lock has a counter of failed attempts and locks out at 3. Claim `NeverLockedOut == attempts < 3`. If TLC refutes it, the trace is the shortest sequence of events that locks a user out: useful to see, and not a bug.

**Real mistakes.**

- *Trusting arithmetic intuition.* "5 from 3 and 7 looks impossible" is a guess. TLC enumerates.
- *Reading a failing run's counts as the model's size.* TLC stops at the first violation, so it reports how far it got.
- *Writing a claim that is the constant `TRUE`.* TLC warns that "The invariant ... is a constant-level formula", and nothing is checked.

**Read more.** How TLC explores states and reports an invariant's counterexample is in [*Specifying Systems*, chapter 14, "The TLC Model Checker"](https://lamport.azurewebsites.net/tla/book.html), in the section on how TLC checks properties.

## 03-03 · Break it on purpose

**The idea.** A pass has two possible meanings: the claim holds in every reachable state, or the reachable states never include the ones that would falsify it, sometimes because there are none at all. TLC gives the same verdict, "no error", for both; only the numbers and `./tla`'s coverage and witness checks tell them apart. An `Init` that contradicts itself (`big = 0 /\ big = Big`) has no initial state, so TLC explores nothing and reports no error, and every invariant holds *vacuously*, including ones you know are false.

The cure is to make the check fail once on purpose. A check you have never seen fail tells you nothing. A *witness* is a state predicate you expect to be reachable, such as `FiveCups == big = 5`. Checking `~FiveCups` as an invariant should fail, and the trace shows how `FiveCups` is reached. The course's witness rule: every passing model names at least one witness in its cfg header (`@witness: FiveCups`), and `./tla` runs that check for you in a wrapper module with `NotW == ~W`.

*Coverage* is the other half. `@coverage: all` asks `./tla` to confirm that TLC computed at least one successor state from every action named in `Next`, that is, that every action was enabled somewhere. A step that changes nothing still counts. A witness can be reached while one action never fires, and every action can fire while a witness stays out of reach. Use both.

**A worked example.** A queue spec passes its invariant "length never exceeds capacity". Witness: `Full == Len(q) = Capacity`. If the witness is never reached, either the queue can never fill (a guard is too strong) or the capacity in the cfg is larger than the producer can ever reach. Both are worth knowing before you trust the invariant.

**Real mistakes.**

- *Trusting a pass with zero distinct states.* That is an empty model.
- *Expecting TLC to flag a contradictory `Init`.* It refuses an `Init` that mentions no variables, such as `FALSE`. The Stretch starter in 03-05 gets `The spec is trivially false because Init is false.` It does not solve `big = 0 /\ big = Big`: that run reports no error in zero distinct states.
- *Reading a violation as a bug.* A violation of `~W` is the evidence you asked for.
- *A weak witness.* A witness that the first state, or a couple of fills, can reach says almost nothing. Pick one that needs the system's real work.

**Read more.** How TLC computes the initial states from `Init` is in [*Specifying Systems*, chapter 14, "The TLC Model Checker"](https://lamport.azurewebsites.net/tla/book.html), in the section on how TLC computes states.

## 03-04 · Reading the numbers

**The idea.** Every run ends with numbers, and each one answers a different question about the model. Learn to read them before you need them, because they are the first sign that a model is smaller or larger than you think. **Distinct states** counts each reachable assignment of values to the variables once. **States generated** counts every state TLC computed, including successors it had already seen; it is larger because many steps lead back to known states. **Depth** is the length, in states, of the longest of the shortest paths from an initial state; an initial state is at depth 1. A trace of k states has k − 1 steps, because the first state comes before any step. <!-- lint-allow: number reason=definitions (depth counted from 1, k - 1 steps), not results -->

Predict the distinct count before you run. For the jugs, `EmptyOrFull` gives an upper bound: count the states with the small jug empty or full, then add those with the small jug partly full and the big one empty or full. With a 3-cup and a 7-cup jug TLC reaches every one of them; with a 4-cup and a 6-cup jug it does not, because an invariant says which states are allowed, not which are reached. When your count and TLC's disagree, either your picture of the spec is wrong or the spec is. Far fewer states than predicted usually means something is stuck; far more usually means something varies that you meant to pin down. <!-- lint-allow: number reason=jug sizes are the constants of the lesson and of the Warm-up, not results -->

**A worked example.** A traffic light with three colours and a pedestrian button that is pressed or not has at most six combinations, three colours times two button positions. If TLC reports all six, every combination is reachable. If it reports fewer, some combination never happens: find out which, and whether that is the design (perhaps the button cannot be pressed while the light is red).

**Real mistakes.**

- *Calling states steps.* Say "a trace of k states (k − 1 steps)". <!-- lint-allow: number reason=the k - 1 formula, not a result -->
- *Treating generated minus distinct as wasted work or double counting.* It measures how often the system revisits states.
- *Quoting durations.* The same counts take different times on different machines; the course never quotes them.

**Read more.** The statistics TLC prints at the end of a run are described in [*Specifying Systems*, chapter 14, "The TLC Model Checker"](https://lamport.azurewebsites.net/tla/book.html), in the section on how TLC checks properties.

## 03-05 · TypeOK, and the check you didn't configure

**The idea.** TLA+ has no types. `TypeOK` is an ordinary invariant that says what kind of value each variable holds, and the course lists it first. It catches slips early, at the state where a wrong value first appears: in the Warm-up, a misspelt `"of"` for `"off"` shows up as a `TypeOK` violation on the step that wrote it, instead of as a deadlock several states later, after the room has cooled under a guard the bad value happens to satisfy. It does not state the requirement; "the room stays comfortable" needs its own invariant.

Of the properties in your module, TLC checks only those the cfg names (`INVARIANT`, `PROPERTY`), plus deadlock unless it is turned off. Separately, it checks every `ASSUME` and stops on any expression it cannot evaluate. A requirement defined in the module but missing from the cfg is never checked, and the run passes. A deadlock is a reachable state where no `Next` step is possible and only stuttering remains. Deadlock checking is on by default; `CHECK_DEADLOCK FALSE` turns it off without changing the system, so a stuck state is still there. Turn it off only when stopping is the design, and say why in a comment. The flag silences every dead end, not only the intended one; a sharper alternative is a disjunct of `Next` that lets the finished state stutter, such as `Done == finished /\ UNCHANGED vars`, with deadlock checking left on. The `TLC` module adds debugging aids: `TLCGet("level")`, evaluated in an invariant, is the number of states on the path from an initial state to the current one, counting both ends (while TLC evaluates `Init` it is zero); `PrintT(e)` prints `e` and is true, so an invariant built on it prints each distinct state once, when TLC first checks it; `Assert(P, msg)` stops TLC with an error quoting `msg` when `P` is false.

No TLC run establishes that a spec is correct. Say what was checked: which invariants, which constants, with which witnesses and coverage.

**A worked example.** A booking spec defines `NoDoubleBooking`, but its cfg lists only `INVARIANT TypeOK`, and its `Book` action never checks for an existing booking. Every run passes, because TLC never evaluates `NoDoubleBooking`. Name it in the cfg, and the next run shows two bookings for one seat.

**Real mistakes.**

- *A config flag as a fix.* With `CHECK_DEADLOCK FALSE`, the stuck thermostat "passes" after exploring a fraction of the states, and its run ends `expected outcome met: coverage-gap SwitchOn`.
- *Constants that make no sense.* With `Band = 0`, TLC stops before any state with an error naming the assumption's position and ending `of module Thermostat is false.`
- *"TLC proved it."* It found no violation in one finite model.

**Read more.** The `TLC` module (`Print`, `Assert`) and deadlock checking are in [*Specifying Systems*, chapter 14, "The TLC Model Checker"](https://lamport.azurewebsites.net/tla/book.html), in the sections on the TLC module and on debugging a specification. For `TLCGet` and `PrintT`, read the definitions and comments in the standard module `TLC.tla`, which ships inside the pinned `tla2tools.jar` (under `tla2sany/StandardModules/`).
