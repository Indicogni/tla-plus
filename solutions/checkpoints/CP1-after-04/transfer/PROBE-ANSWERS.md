<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP1 transfer · Answers

Compare these with your first answers to the original prompts. The progress page shows delayed-transfer accuracy next to first-attempt accuracy; a probe you got right in the chapter and wrong here is the one to revisit. The option letters are not the original ones, so remembering a letter does not help.

**Probe 1** re-poses 04-02 a (the glued clock checked against the hour clock). **Answer: x) No violation.**

A spec of the shape `Init /\ [][Next]_vars`, which `Lift`'s is, says which steps are allowed. It never says that any step has to happen. Every step of `StuckLift` leaves `floor` and `doors` as they were, and for `Lift`'s box that is a stuttering step, which `[Next]_vars` allows. The first state matches `Lift`'s `Init`. So every behavior of `StuckLift` is a behavior of `Lift`. `StuckLift.cfg` in this folder checks `Lift`'s spec as a property of `StuckLift`, with the top floor `Top = 2`, and finds no violation. The reasoning above, not the cfg, is why the answer holds for any `Top`.

- w) TLC reports a deadlock when a state has no `Next` step at all. `StuckLift`'s one action is always enabled: it leads from the state back to itself. And deadlock is TLC's own check on `Next`, not a verdict on a property.
- y) "Is not doing what `Lift` describes" reads `Lift` as a list of things that must happen. It is a list of things that may. Making a lift move is a different kind of property, which chapter 09 introduces.

**Probe 2** re-poses 02-04 b (the clock that ticks with an implication). **Answer: w) It counts up to 3, then stops with an error.**

At 3 the left side of `=>` is false, so the whole implication is true, whatever `jobs'` is. As mathematics, the counter may jump to any value at all from there. TLC cannot enumerate "any value", so it stops: "Successor state is not completely specified by the next-state action. The following variable is not defined: jobs." (`CappedQueue.cfg`, which shows the counts up to 3 first).

- x) That reads `=>` as "if the guard holds, do the step". An implication does not do anything. A false left side makes it true, for every possible new value, which is the opposite of a step that cannot happen.
- y) Nothing in the formula says the count stays. TLC does not fill in "unchanged" for a variable an action leaves unconstrained; it refuses.
