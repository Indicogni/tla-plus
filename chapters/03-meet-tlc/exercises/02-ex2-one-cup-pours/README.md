---
id: 03-02-ex2
tier: core
minutes: 8
lesson: 03-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-02-ex2 · One-cup pours

**Tier:** core. **Time:** about 8 minutes.

A teammate rewrote both pours to move one cup at a time: "Same amounts reachable, simpler actions." `TypeOK` passes and the witness `FiveCups` is reached, so the review looks green.

But the teammate's jugs have no markings either. Pouring one cup at a time means pouring by eye.

1. Run `./tla check 03-02-ex2`. It passes.
2. Fill gap g1: `EmptyOrFull` says that after every move, at least one jug is empty or full. Write it as a state predicate.
3. Run the check. Read the counterexample: which move broke it, and what would you write in the review?

You are not fixing the teammate's pours here. Your goal is the counterexample that shows the change is not harmless. The check also runs `MCKitchenMeasures.cfg`, the course's own test of your claim: the same jugs with the lesson's real pours, where `EmptyOrFull` must hold. A claim that fails there is not the requirement. Leave those two `MC` files as they are.

Hints: `HINTS.md`, under "03-02-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/03-meet-tlc/exercises/02-ex2-one-cup-pours/`; open it after you have a passing answer of your own.

Both cfgs must meet their goals: "goal met: violation EmptyOrFull" for `KitchenMeasures.cfg`, and "goal met: pass" for `MCKitchenMeasures.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 03-02-ex2` prints "goal met: violation EmptyOrFull".
