<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

| Term | Meaning | Lesson |
|---|---|---|
| State | An assignment of a value to every variable of the spec. Nothing in it is special, not even a program counter. | 01-01 |
| Step | A pair of states: the one before and the one after. | 01-02 |
| Behavior | An infinite sequence of states. A program that halts is modelled by its last state repeating forever. | 01-03 |
| Lasso | A finite path that ends by looping back into itself. It is how an infinite behavior fits inside a finite state graph. | 01-03 |
| Action | A formula about a step. Unprimed variables refer to the state before, primed variables to the state after. | 02-01 |
| Frame condition | The part of an action that says which variables stay the same, usually written with `UNCHANGED`. | 02-02 |
| SANY | The TLA+ parser and semantic checker. It catches syntax and scoping errors before TLC runs. | 03-01 |
| TLC | The explicit-state model checker. It explores the reachable states of one finite model. | 03-01 |
| Invariant | A state predicate that should hold in every reachable state. TLC checks the ones listed under `INVARIANT` in the `.cfg`. | 03-02 |
| Counterexample | A trace that TLC prints to show how a check fails. | 03-02 |
| Witness | A state you expect to be reachable. Checking that its negation is violated shows the model can get there, so a passing check is not passing by doing nothing. | 03-03 |
| Distinct states | The number of different states TLC found. Generated states also count repeats. | 03-04 |
| Depth | The number of breadth-first levels TLC explored, with the initial states as the first level. | 03-04 |
| TypeOK | An ordinary invariant that states the set each variable ranges over. TLA+ itself is untyped. | 03-05 |
| Stuttering step | A step that leaves the variables in the subscript unchanged. Every spec of the form `Init /\ [][Next]_vars` allows them. | 04-02 |
| Model value | A constant that TLC treats as an uninterpreted value, equal only to itself. | 05-05 |
| Interleaving | One ordering of the atomic steps of several processes. A concurrent system's behaviors include every interleaving the spec allows. | 06-01 |
| Deadlock | A reachable state in which no `Next` step is possible. TLC reports it unless the `.cfg` turns the check off. | 06-05 |
| PlusCal | An algorithm language that translates to TLA+. Labels mark the atomic steps. | 07-01 |
| Safety property | A property that a finite prefix of a behavior can refute: something bad never happens. | 09-01 |
| Liveness property | A property that no finite prefix can refute: something good eventually happens. | 09-01 |
| Weak fairness | An assumption that an action that stays enabled forever eventually takes a step. | 10-02 |
| Strong fairness | An assumption that an action that is enabled again and again eventually takes a step, even if it is disabled in between. | 10-03 |
| Refinement mapping | Definitions of the abstract spec's variables in terms of the detailed spec's variables, used to check that the detailed spec implements the abstract one. | 11-03 |
| Symmetry set | A set of model values TLC may permute to skip equivalent states. It can hide bugs, and it can make liveness checking unsound. | 12-03 |
| Inductive invariant | An invariant that holds initially and is preserved by every step from any state that satisfies it, reachable or not. | 12-05 |
| Trace validation | Checking that a log of a real run is a behavior the spec allows. | 14-02 |
| Mutant | A copy of a spec with one deliberate change. A good property set catches it. | 00-04 |
