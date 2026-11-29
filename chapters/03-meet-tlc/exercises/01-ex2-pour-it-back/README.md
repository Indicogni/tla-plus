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

1. Run `./tla check 03-01-ex2`. Read the starter result: the `starter state` line names the outcome the cfg's author expected, `coverage-gap PourBigIntoSmall`. Which action is missing?
2. Fill gap g1: pour the big jug into the small one until the big jug is empty or the small one is full. `PourSmallIntoBig`, a few lines above, is a worked example of the opposite direction.
3. Run the check. The cfg checks `TypeOK` and `EmptyOrFull`, every action must fire, and the witness `FiveCups` must be reached.

A pour that moves too much can break `TypeOK`, and a pour that stops early can break `EmptyOrFull`; both are worth trying on purpose once. The checks do not catch every wrong pour. A pour that moves nothing still counts as fired, and an all-or-nothing pour passes too, because all of this model's states are reachable without `PourBigIntoSmall`. Compare your action with `PourSmallIntoBig` line by line before you call it done.

Hints: `HINTS.md`, under "03-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/03-meet-tlc/exercises/01-ex2-pour-it-back/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 03-01-ex2` prints "goal met: pass".
