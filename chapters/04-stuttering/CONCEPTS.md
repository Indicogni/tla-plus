<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 04 · Stuttering and the shape of a spec

A recap of each lesson in plain words, for when you come back later. It is not a replacement for the lessons: they have the predictions, the runs and the derivations. The error messages quoted here are the real ones, from the course's generated output on the pinned tools.

## 04-01 · The shape of every spec

**The idea.** Every spec so far is one formula, `Spec == Init /\ [][Next]_vars`, true or false of a whole behavior; from chapter 09 on, some specs add a fairness conjunct to this shape. `Init` is a claim about the first state. `[]`, read "always", says that what follows holds at every step. `[Next]_vars`, read "square `Next` sub `vars`", is short for `Next \/ (vars' = vars)`: a `Next` step, or a step that leaves every variable in `vars` with the value it had. So `Spec` says: start in an `Init` state, and then every step is a `Next` step or changes nothing. A step that changes none of the subscript's variables is a *stuttering step*. `Spec` always allows it, and no cfg line is needed.

The mirror image is `<<A>>_v`, read "angle `A` sub `v`", short for `A /\ (v' # v)`: an `A` step that really changes `v`. The square form forgives steps that change nothing; the angle form insists on change. Fairness, in chapter 10, is defined with the angle form.

*TLA* is the logic: state predicates, actions, `[]`, `[A]_v`, `<<A>>_v`. *TLA+* is the language around it: modules, constants, variables, definitions and ordinary mathematics. In `Spec`, the box and the subscript are TLA; `Init` and `Next` are TLA+ definitions.

**A worked example (not from the exercises).** A turnstile has one variable, `locked`, and one action, `Toggle`, which flips it. The behavior `TRUE, TRUE, FALSE, FALSE, TRUE` satisfies `[][Toggle]_locked`: the two repeats are stuttering steps and the two changes are `Toggle` steps. Adding an action `Pause == UNCHANGED locked` to `Next` allows no new behavior, because `[Toggle \/ Pause]_locked` and `[Toggle]_locked` are the same action. `<<Pause>>_locked` is false of every step.

**Real mistakes.**

- *Reading the box as "every step is a `Next` step".* The subscript adds the stuttering steps.
- *Leaving out the box.* With `Spec == Init`, there is no next-state action for TLC to explore, and it stops before the first state: "The configuration file did not specify the next state predicate." The cfg is fine; `Spec` has no next-state action.
- *Expecting a do-nothing action to add states.* `RestingClock` has the same distinct count as `HourClock`, and more generated states: each `Rest` step lands where it started.

**Read more.** The hour clock, its behaviors and the box with its subscript are the subject of [*Specifying Systems*, chapter 2, "Specifying a Simple Clock"](https://lamport.azurewebsites.net/tla/book.html) (the book is free to download from that page).

## 04-02 · Stuttering steps

**The idea.** A stuttering step leaves the *subscript's* variables unchanged, not the universe. The stuttering disjunct of `[Advance]_hr` mentions only `hr`, and an action says nothing about a variable it does not mention, so any other variable may do anything in that step. A minute tick, which changes `min` and leaves `hr` alone, is a stuttering step for the hour clock and not for the minute clock. Stuttering is always relative to a subscript. That is what lets a spec describe one part of a system and leave the rest alone, and what lets one spec sit inside a bigger one.

A spec of this shape says which steps are allowed, never that a step must happen. A clock whose hand is glued at its starting hour satisfies the hour clock's spec: its one behavior stutters for ever. Everything such a spec promises is safety, "nothing bad happens". Promises that something good happens come in chapters 09 and 10, as separate formulas.

`Hour == INSTANCE HourClock` brings in another module's definitions under the prefix `Hour!`, matching its variables with this module's variables of the same names. `PROPERTY HourSpec`, with `HourSpec == Hour!Spec`, asks TLC to check that every behavior of this spec satisfies the hour clock's spec: the implication `Spec => HourSpec`.

**A worked example.** A thermostat spec has `temp` and `heater`. A separate spec of the heater alone, `HInit /\ [][Switch]_heater`, is satisfied by the thermostat when its initial states satisfy `HInit` and every thermostat step either is a `Switch` step or leaves `heater` alone. Steps where only `temp` changes are stuttering steps for the heater's spec.

**Real mistakes.**

- *"A stuttering step freezes everything."* Then the minute clock would break the hour clock's spec on its first tick. TLC finds no violation.
- *A "wait" action that names only some variables.* `Wait == UNCHANGED side` in a two-variable ferry: "Successor state is not completely specified by action Wait of the next-state relation. The following variable is not defined: cars." The spec allowed waiting already; delete the action, or make it `UNCHANGED vars`.
- *Reading a pass of the hour clock's spec as "the clock keeps going".* The glued clock passes too.

**Read more.** Why a spec allows stuttering steps is discussed with the hour clock in [*Specifying Systems*, chapter 2, "Specifying a Simple Clock"](https://lamport.azurewebsites.net/tla/book.html).

## 04-03 · Why the subscript

**The idea.** `[]` accepts a state predicate or a temporal formula. It does not accept a bare action, with one exception: `[A]_v`. So `Spec == Init /\ []Next` is rejected before TLC starts. There is no way to write "every step is a `Next` step" in TLA, and that is deliberate: such a formula would be false of every system that does anything else as well. Because every box allows the steps that leave its subscript alone, and TLA has no temporal "next" operator (a primed variable may appear only inside an action), every TLA formula is *stuttering invariant*.

The subscript is a choice: the variables the formula is about. A formula `[][A]_v` used as a claim rather than as the spec is an *action property*. It goes on a `PROPERTY` line, and TLC evaluates its action on every step of the state graph. `[][HourNext]_hr` holds on the minute clock; `[][HourNext]_<< hr, min >>` fails on the first minute tick, because `min` is in its subscript and a minute tick is not an hour step. Too wide a subscript, one that lists a variable the requirement is not about, breaks a property on legitimate steps. Too narrow a subscript, one that leaves out a variable the requirement is about, misses the changes it was meant to catch: "the time only moves forward" written with subscript `hr` lets the minute hand run backwards. A subscript aimed at the wrong variable, such as `[][HourNext]_min`, is neither: it asks the minute hand to move like an hour hand, and fails on the first minute tick. Action properties state requirements about change, which no invariant can: one state does not know how it was reached.

**A worked example.** A bank account with `balance` and `statementsSent`. "The balance changes only by a deposit or a withdrawal" is `[][Deposit \/ Withdraw]_balance`. With `<< balance, statementsSent >>` as the subscript, the first monthly statement would break it, though no money moved.

**Real mistakes.**

- *The bare box.* SANY: "[] followed by action not of form [A]_v."
- *An action property under `INVARIANT`.* TLC: "The invariant WatchesHour is not a state predicate (one with no primes or temporal operators)." Use `PROPERTY`.
- *A subscript that is the whole state by habit.* "So that no change slips past" sounds careful and makes the property fail on every step of every other part of the system.

**Read more.** The syntax of TLA, in which an action appears under `[]` only in the form `[A]_f`, and the reason for it, are in Leslie Lamport's paper "The Temporal Logic of Actions" (*ACM Transactions on Programming Languages and Systems*, 1994), listed on [his publications page](https://lamport.azurewebsites.net/pubs/pubs.html).

## 04-04 · The frame-rate test and the shadow

**The idea.** Film a clock at one frame per minute, then at one per second. The hour hand's story is the same; only the number of repeated frames changes. A TLA formula cannot tell the films apart: adding or removing steps that leave its variables alone never changes its truth. That is stuttering invariance. Every formula has it because every box allows the steps that leave its subscript alone, and because TLA has no temporal operator that means "in the next state": primes appear only inside actions, and an action sits under `[]` only as `[A]_v`. The cost is that no formula can count steps. "The hour hand moves at every step" cannot be written: `[]` refuses the bare action, and `[][hr' # hr]_hr` is true of every behavior there is. A step is a change, not a unit of time; when time matters, model it with a variable.

The payoff is the *shadow*. Keep only `hr` from each state of a minute-clock behavior: the result is an hour-clock behavior with stuttering steps inserted, and stuttering invariance means the hour clock's spec accepts it. Checking `HourSpec` as a property of the minute clock is checking that every shadow is allowed. Chapter 11 calls this refinement. A shadow check sees only the shadow: a travel clock whose hour hand jumps forward in mid-hour passes, and one whose hand can go back fails.

**A worked example.** A file-upload spec has `bytesSent` and `status` ("idle", "sending", "done"). The shadow onto `status` should satisfy a three-state spec, `idle` then `sending` then `done`. Every step that only sends more bytes is a stuttering step of the status spec. A step that goes from `done` back to `sending` breaks it. A step that jumps to `done` before all the bytes are sent does not: the status spec does not know about bytes.

**Real mistakes.**

- *A property that cannot fail.* `HourAlwaysMoves == [][hr' # hr]_hr` passes on the minute clock, with full coverage and a reached witness, because those are facts about the spec. What tells a meaningful pass from this one is a spec broken on purpose that the property must reject.
- *Expecting a shadow check to compare variables.* The forward-only travel clock passes.
- *Checking a whole instantiated spec and expecting a name in the verdict.* If a cfg checks `PROPERTY HourSpec` and the box inside it fails, TLC names the failed part by its line and column in `HourClock.tla`, not by any name in your module, and `./tla` cannot say which property it was. That is why `TravelClock.cfg` checks `HourSteps`, the step half of `HourSpec`, on its own, and gets "action property HourSteps violated".

**Read more.** Stuttering invariance, and implementation as implication between specs, are central to Leslie Lamport's paper "The Temporal Logic of Actions" (*ACM Transactions on Programming Languages and Systems*, 1994), listed on [his publications page](https://lamport.azurewebsites.net/pubs/pubs.html). Chapter 11 of this course builds on them.
