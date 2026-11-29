---
id: 03-01-ex2
tier: core
minutes: 8
lesson: 03-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-01-ex2 · Pour it back

**Tier:** core. **Time:** about 8 minutes.

This copy of `KitchenMeasures.tla` has five of its six moves. `PourBigIntoSmall` is a placeholder that can never happen, so TLC finds no violation and the action never fires.

1. Run `./tla check 03-01-ex2`. It runs several cfgs; read the first block, for `KitchenMeasures.cfg`. Its `starter state` line names the outcome the cfg's author expected, `coverage-gap PourBigIntoSmall`. Which action is missing? (The other blocks, the course's own tests, stop on a violation until the gap is filled.)
2. Fill gap g1: pour the big jug into the small one until the big jug is empty or the small one is full. `PourSmallIntoBig`, a few lines above, is a worked example of the opposite direction.
3. Run the check. `KitchenMeasures.cfg` checks `TypeOK` and `EmptyOrFull`, every action must fire, and the witness `FiveCups` must be reached.

A pour that moves too much can break `TypeOK`, and a pour that stops early can break `EmptyOrFull`; both are worth trying on purpose once. Those invariants miss a pour that moves nothing, or one that pours only when everything fits, because every state of this model is reachable without `PourBigIntoSmall`. So the check also runs the course's own test, which compares your pour, step by step, with `PourSmallIntoBig` read with the jugs swapped. `MCKitchenMeasures.cfg` runs it with jugs of 3 and 7 cups, and `MCKitchenMeasures.other.cfg` with 4 and 9, so sizes written as numbers instead of `Small` and `Big` fail. Leave the `MC` files as they are.

Hints: `HINTS.md`, under "03-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/03-meet-tlc/exercises/01-ex2-pour-it-back/`; open it after you have a passing answer of your own.

Every cfg must meet its goal, "goal met: pass". If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 03-01-ex2` prints "goal met: pass".
