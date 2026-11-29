<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 02 · Actions are formulas

A recap of each lesson in plain words, for when you come back later. It is not a replacement for the lessons: they have the predictions, the runs and the derivations. The error messages quoted here are the real ones, from the course's generated output on the pinned tools.

## 02-01 · Primes

**The idea.** A *state* gives every variable a value. A *step* is a pair of states, an old one and a new one. An *action* is a formula that talks about both: an unprimed variable such as `hour` is its value in the old state, and the primed `hour'` (read "hour prime") is its value in the new state. Hand an action a pair of states and it is true or false. So `hour' = hour + 1` is not an instruction to store anything; it is an equation that is true of the pair 3 to 4 and false of the pair 3 to 5. A spec's `Next` is the action that says which steps the system may take, and the state graph is what you get by starting from `Init` and following every pair that makes `Next` true.

Because an action is a formula, `hour' = e` and `e = hour'` mean the same thing. TLC, however, computes next states with a shortcut: it reads conjuncts left to right and, when it meets `x' = e` with `x'` still lacking a value, it gives `x'` the value of `e`. With `=`, it does this only when `x'` stands alone on the left; with the primed variable on the right, TLC tries to evaluate it and stops. (`UNCHANGED x` and `x' \in S` also give `x'` a value; lessons 02-02 and 02-04.)

**A worked example (not from the exercises).** A step counter on a watch has `steps' = steps + 1`. The pairs 40 to 41 and 0 to 1 satisfy it; 40 to 40 and 40 to 42 do not. Written `steps + 1 = steps'`, the action is true of exactly the same pairs, and TLC cannot run it.

**Real mistakes.**

- *Reading `=` as assignment.* There is nothing to assign to. The formula describes which steps count; it does not perform one.
- *Writing the prime on the right.* TLC stops at the first step it computes. The summary says "TLC error: TLC threw an unexpected exception." and the raw log says "In evaluation, the identifier hour is either undefined or not an operator." It names the variable without its prime.
- *Reading `hour'` as `hour`.* Then `hour' = hour + 1` looks like a contradiction. They are two values from two states.

**Read more.** [*Specifying Systems*, chapter 2, "Specifying a Simple Clock"](https://lamport.azurewebsites.net/tla/book.html) builds a clock spec from the same idea (the book is free to download from that page).

## 02-02 · UNCHANGED and the frame

**The idea.** An action constrains only what it says. If it never mentions `alarm'`, every value of the new alarm makes it true, so in the logic the alarm may become anything at all after that step: "on", "ringing", 42 or a set. The conjuncts that say which variables an action leaves alone are its *frame condition* (its *frame*, for short), and TLA+ makes you write them down. `UNCHANGED alarm` means `alarm' = alarm`; `UNCHANGED << b, c >>` says both keep their values. <!-- lint-allow: number reason=42 is an arbitrary example value, not a count -->

TLC must give every variable a value in every next state. When no conjunct gives one, it does not guess "unchanged" and it does not try every value; it stops with an error and shows the variable as `null` in the trace. That refusal is a limit of TLC's machinery that happens to catch this mistake. It is not a check of your design: write the loose version on purpose (`alarm' \in {"off", "on", "ringing"}`) and TLC runs it, and only your requirements stand between you and an alarm ringing at 1.

**A worked example (not from the exercises).** A thermostat has `mode` and `target`. An action `Raise == target' = target + 1` forgets `mode`. In the logic, raising the target may also switch the heating to cooling. The fix is `Raise == /\ target' = target + 1 /\ UNCHANGED mode`.

**Real mistakes.**

- *Assuming unmentioned means unchanged.* That is how programs work, not formulas.
- *Forgetting one variable in a multi-variable action.* TLC names it: "Successor state is not completely specified by action Tick of the next-state relation. The following variable is not defined: alarm."
- *Fixing the error by widening.* Replacing the missing frame with `x' \in S` silences TLC and gives you the loose spec, where anything may change.

**Read more.** [*Specifying Systems*, chapter 3, "An Asynchronous Interface"](https://lamport.azurewebsites.net/tla/book.html), introduces `UNCHANGED` in a spec with several variables.

## 02-03 · Or means "may"

**The idea.** A pair of states satisfies `A \/ B` when it satisfies `A` or `B` or both. So when `Next` is a disjunction of named actions, every step that changes the state is a step of at least one of them (steps that change nothing are always allowed too, chapter 04), and when two of them can take a step from the same state, the spec allows both next states. That is *nondeterminism*: the spec leaves a choice open because the real system leaves it to something you did not model, such as a sensor, a network or a person. Read `\/` in an action as "may". TLC evaluates every disjunct of `Next` in each state and keeps every next state any of them yields; in its default mode it never picks one, and it is not random (chapter 12 meets its random simulation mode).

A disjunction can also sit inside one action, as in `DialLock`'s `TurnA`, which turns a wheel one click up or one click down. Shared guards and frames sit outside the `\/`. Each disjunct is one complete way the step can go, so each must settle every variable that the shared part does not. `Init` can be a disjunction too, giving several initial states.

**A worked example (not from the exercises).** A vending machine's `Vend` has a shared guard, `cans > 0 /\ ~jammed`, outside a disjunction: it may drop a can or jam, `\/ /\ cans' = cans - 1 /\ UNCHANGED jammed` and `\/ /\ jammed' = TRUE /\ UNCHANGED cans`. Every requirement now has to hold after a jam as well as after a sale, and TLC checks both.

**Real mistakes.**

- *Reading `\/` as if/else-if.* A disjunction has no order and no "first match".
- *Expecting a random pick.* One TLC run covers every branch that the spec allows, in this finite model. That is the difference between enumeration and testing.
- *Half-finished disjuncts.* A branch that leaves a variable without a value stops TLC with "not completely specified". The message names the action when `Next` is a disjunction of named actions, and says "the next-state action" when there is only one.

**Read more.** [*Specifying Systems*, chapter 1, "A Little Simple Math"](https://lamport.azurewebsites.net/tla/book.html), covers the propositional logic behind `\/`; its later chapters use disjunctions for exactly this kind of choice.

## 02-04 · Just enough logic

**The idea.** Read every formula as a filter. For a claim about states the candidates are states; for an action they are pairs of states. `P /\ Q` ("and") passes a candidate when both pass it, so adding a conjunct narrows. `P \/ Q` ("or") passes it when either does, so adding a disjunct widens. `~P` ("not") flips. `P => Q` ("implies") passes every candidate that P rejects, and filters only inside P. For a finite S, `\E x \in S : P` ("there exists") is a long `\/` over S, and `\A x \in S : P` ("for all") is a long `/\`.

Implications are the right shape for conditional requirements ("whenever the alarm rings, the hour is 7") and the wrong shape for actions: an action written as `P => x' = e` allows every step where P is false, with any new `x`. TLC then reports "not completely specified" where P fails.

TLC reads an action left to right, looking inside `\/`, `\E`, `IF` and `=>`. `x' = e`, `x' \in S` and `UNCHANGED x` *produce* candidates when `x'` has no value yet; any other expression that reads `x'`, such as `x' > 0`, only *tests*. A test before its producer stops TLC, although the logic is the same in either order.

**A worked example (not from the exercises).** A heater's requirement, "whenever the heater is on, the room is below the target": `heater = "on" => temp < target`. Read it as a query: is there any reachable state with the heater on and the room at or above the target? States with the heater off are not part of the question, and the implication lets them pass. Written as an action, `heater = "on" => temp' = temp + 1` would let the temperature jump anywhere whenever the heater is off.

**Real mistakes.**

- *A filter before its producer.* `x' > 0 /\ x' = 1` stops TLC: "In evaluation, the identifier x is either undefined or not an operator." Swap the conjuncts.
- *An implication used as a guard.* `hour # 12 => hour' = hour + 1` allows anything at 12, and TLC stops there: "Successor state is not completely specified by the next-state action. The following variable is not defined: hour."
- *`\/` where you meant `/\` in a requirement.* `open => (a = 2 \/ b = 0 \/ c = 1)` lets the lock open when any single wheel is right.

**Read more.** [*Specifying Systems*, chapter 1, "A Little Simple Math"](https://lamport.azurewebsites.net/tla/book.html) for the connectives and quantifiers, and chapter 14, "The TLC Model Checker", for how TLC computes next states.
