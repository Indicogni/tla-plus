<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP1 classify · Answers

Mark an item right only if your reason holds up as well as your label. Items 1 to 6 and 10 name a cfg in this folder that shows what TLC or SANY does: run `./tla check solutions/checkpoints/CP1-after-04/classify` to see every one. Each item ends with the likeliest wrong answer and the lessons to reread if you gave it.

**1. An action. Not on an `INVARIANT` line.** It mentions primed variables, so it is true or false of a pair of states, a step, not of one state. An invariant is checked one state at a time, so TLC refuses the cfg before exploring anything: "The invariant Rise is not a state predicate" (`ClassifyLift.action.cfg`).
If you said "a state predicate, since there is no `[]` in it": the primes are what make it an action. `floor'` is the floor after the step, so the formula needs two states to be true or false. *Reread 02-01, 04-03.*

**2. Infinite.** A behavior never ends. When nothing more can happen, the last state repeats forever through stuttering steps, steps that change no variable. TLC reports that state as a deadlock unless the cfg turns deadlock checking off (`ClassifyTransfers.cfg`, then `ClassifyTransfers.nodeadlock.cfg` with `CHECK_DEADLOCK FALSE`). That is a report about the model, and whether it is a bug depends on whether something should still be able to happen.
If you said "finite, it ends when the transfers finish": that is how a log looks, not a behavior. A system that stops is a system whose state stops changing. *Reread 01-03, 03-05.*

**3. A temporal formula, on a `PROPERTY` line.** The leading `[]` (read "always") makes it a claim about whole behaviors: every step either starts with the doors shut or leaves `floor` unchanged. It is an action property. Put it on an `INVARIANT` line and TLC refuses it with the same message as item 1 (`ClassifyLift.box.cfg`); on a `PROPERTY` line it is checked (`ClassifyLift.cfg`).
If you said "`INVARIANT`, because it is a safety rule that must always hold": it is a safety rule, but about steps, and an invariant can only look at one state. *Reread 04-03.*

**4. Yes, TLC catches it, and the report says `TypeOK` is violated.** TLC has no idea what a name means. Every formula on an `INVARIANT` line is checked in every reachable state, and the first `Sell` breaks the sum (`ClassifyShop.cfg`). The cost is in the report: "TypeOK is violated" reads as a value out of range, when the books have stopped adding up. A separate invariant named for the owner's rule would have said so.
If you said "no, `TypeOK` only checks types": `TypeOK` is a convention for readers, not a keyword. *Reread 03-05.*

**5. No.** The step leaves `hr` unchanged, so for the subscript `hr` it is a stuttering step, and `[HourTick]_hr` allows it. The property constrains only steps that change `hr`. `ClassifyClock.cfg` checks `[][HourTick]_hr` on a clock whose minute ticks leave the hour alone, except the tick that wraps, which is also an `HourTick`, and finds no violation. With the subscript `<<hr, min>>` the same minute tick does break it (`ClassifyClock.wide.cfg`), because then it is not a stuttering step.
If you said "yes, because `min` changed and that step is not an `HourTick`": the subscript decides which changes count, and `min` is not in it. *Reread 04-02, 04-03.*

**6. A parse error.** `[]` takes a temporal formula, and a state predicate counts as one. An action can sit under `[]` only when wrapped as `[A]_v`. SANY reads the module, then rejects it when it checks what kind of formula each operator is given (level checking): "[] followed by action not of form [A]_v." TLC never runs, and `./tla` reports this as a parse error (`ClassifyNoSubscript.cfg`). The subscript is what lets a spec allow stuttering steps.
If you said "a pass, for a stricter spec in which something changes at every step": that is what your teammate meant, but TLA has no way to say it, and SANY stops before TLC starts. *Reread 04-03.*

**7. No.** A pass is evidence only about the states TLC reached, and here that is the initial state: the bad states may be out of reach of a spec that does nothing. With full coverage and a reached witness, it is evidence for the model at these constants and bounds, and still says nothing about larger instances. `./tla` checks coverage and witnesses and prints "goal not met" when either fails.
If you said "yes, no violation is no violation": a model that never moves cannot break anything, so its silence is about the model, not the system. *Reread 03-03, 03-05.*

**8. Allowed by `Spec`, not a step of `Next`.** Both variables keep their values, so it is a stuttering step for the subscript `<<hr, min>>`, and `[Next]_<<hr, min>>` allows it. `Next` always changes `min`, so this step is not a `Next` step. Every spec of the shape `Init /\ [][Next]_vars` allows stuttering.
If you said "not allowed, because `Next` always changes `min`": that answers the second question, not the first. The box has a second way to take a step. *Reread 04-01, 04-02.*

**9. A state predicate, on an `INVARIANT` line.** No primes and no temporal operators: it is true or false of a single state, and TLC checks it in every reachable state.
If you said "a temporal formula, since an invariant has to hold always": the "always" comes from the `INVARIANT` line, which checks the predicate in every reachable state. The formula itself looks at one state. *Reread 03-02.*

**10. As mathematics, nothing: `y'` can be any value at all.** The action constrains only `x'`, so a step of it may set `y` to anything. TLC cannot enumerate "anything", so it stops with an error: "Successor state is not completely specified by the next-state action. The following variable is not defined: y." (`ClassifyHalfFrame.cfg`). The fix is `UNCHANGED y`, or whatever `y'` should really be.
If you said "`y` stays as it was": that is how a program reads, and TLC will not guess it for you. *Reread 02-02.*

Scoring: eight or more right, with reasons, is a pass. Fewer than eight: reread the lessons named on the items you missed before you take the spec.
