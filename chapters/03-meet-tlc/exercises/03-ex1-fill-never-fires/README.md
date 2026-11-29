---
id: 03-03-ex1
tier: warm-up
minutes: 5
lesson: 03-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-03-ex1 · The fill that never fires

**Tier:** warm-up. **Time:** about 5 minutes.

Every invariant in `KitchenMeasures.cfg` passes. A reviewer would wave it through. One line of `./tla`'s output disagrees.

1. Run `./tla check 03-03-ex1` and read every line of the first block, for `KitchenMeasures.cfg`. The line `starter state: expected outcome met (coverage-gap FillBig)` says the cfg's author knew this action never fires. Read `FillBig`'s guard aloud: when is it true?
2. Can the jugs still reach 5 cups without that action? Work out a route by hand, using only the other five moves.
3. Fill gap g1 so that the action does what its comment says, and run the check again. This time `./tla` checks coverage and the witness `FiveCups` itself.

Coverage asks only that `FillBig` fires somewhere, so a guard that is too narrow, such as `big = 0`, satisfies it. The check therefore also runs the course's own test: in every reachable state it compares `FillBig` with `FillSmall` read with the jugs swapped. `MCKitchenMeasures.cfg` runs it with jugs of 3 and 7 cups, and `MCKitchenMeasures.other.cfg` with 4 and 9, so a guard that writes a size as a number instead of `Big` fails. Both stop on the starter too, in the initial state; read them after the first block. Leave the `MC` files as they are.

This is the case for coverage: the invariants were all true, and a state you care about may still be reachable, while a whole action of the spec never did anything.

Hints: `HINTS.md`, under "03-03-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/03-meet-tlc/exercises/03-ex1-fill-never-fires/`; open it after you have a passing answer of your own.

Every cfg must meet its goal, "goal met: pass". If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 03-03-ex1` prints "goal met: pass".
