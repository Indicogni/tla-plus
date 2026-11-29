---
id: 04-03-ex3
tier: stretch
minutes: 40
lesson: 04-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 04-03-ex3 · Drawbridge

**Tier:** stretch. **Time:** about 40 minutes.

A blank page, almost. `Drawbridge.tla` names the variables, the actions, the requirements and a witness; every body is a placeholder. You write the rest, including `Spec` and the cfg.

The bridge:

- The road bridge is down (cars cross) or up (boats pass). Road gates on both banks are open or closed.
- Boats arrive one at a time and wait, at any time there is room: up to `MaxBoats` of them.
- The gates may close at any time they are open. They may open only while the bridge is down.
- The bridge lifts only with the gates closed and a boat waiting. Under a lifted bridge, boats pass one at a time. The bridge comes down on its own step: nothing else happens in that step.
- `RoadSafe`, an invariant: whenever the bridge is up, the gates are closed.
- `BridgeBehindGates`, an action property: the bridge moves only while the gates are closed, before the move and after it.

Steps:

1. Run `./tla check 04-03-ex3`. Read the starter error: what does TLC say about a `Spec` that is `FALSE`?
2. Fill gaps g1 to g11 in `Drawbridge.tla`, then gap g12 in `Drawbridge.cfg`: the spec, `MaxBoats = 2`, both invariants and the action property.
3. Run the check until it passes with every action firing and the witness reached. `Drawbridge.cfg` also checks the box in your `Spec` (its header says `@subscript: all`): if TLC reports that the subscript leaves out a variable, the goal is not met, because the box then lets that variable change at any time. TLC reads the box only from `SPECIFICATION Spec`, so a cfg that names `INIT` and `NEXT` instead does not meet the goal either. Write the subscript as a tuple of the variables, as lesson 04-03 does: a variable inside a record or a function in the subscript counts as left out. The run also checks six cfgs the course wrote. Five run your `Init` and `Next` with one extra step. In `MCDrawbridge.cfg` and `MCDrawbridge.raise.cfg` a hurried operator lowers the bridge and opens the gates in one step (`LowerAndOpen`), or closes the gates and lifts the bridge in one step: your `BridgeBehindGates` must fail on both. In `MCDrawbridge.open.cfg` the bridge lifts with the gates open, and your `RoadSafe` must fail. In `MCDrawbridge.squeeze.cfg` a boat joins a full queue, and your `TypeOK` must fail. In `MCDrawbridge.turnback.cfg` a waiting boat turns back, which breaks no rule, so `TypeOK`, `RoadSafe` and `BridgeBehindGates` must all hold. The sixth, `MCDrawbridge.rules.cfg`, adds no step: it checks your `Init` and actions against the rules above, one formula per rule, and must pass. Leave the `MCDrawbridge` files as they are.
4. Now the question this exercise is about. Would `RoadSafe` catch `LowerAndOpen`? Predict, then find out: in a copy, add `LowerAndOpen` to your own `Next` and run your own cfg. Why can the invariant not see it?

Hints: `HINTS.md`, under "04-03-ex3 hint 1" to "hint 3". The solution is in `solutions/chapters/04-stuttering/exercises/03-ex3-drawbridge/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires, a witness is not reached or the subscript of your box leaves out a variable, `./tla` prints "goal not met" and exits with code 1.

All seven cfgs must meet their goals: "goal met: pass" for `Drawbridge.cfg`, `MCDrawbridge.turnback.cfg` and `MCDrawbridge.rules.cfg`, "goal met: property BridgeBehindGates" for `MCDrawbridge.cfg` and `MCDrawbridge.raise.cfg`, "goal met: violation RoadSafe" for `MCDrawbridge.open.cfg`, and "goal met: violation TypeOK" for `MCDrawbridge.squeeze.cfg`.

Done when: `./tla check 04-03-ex3` prints "goal met: pass".
