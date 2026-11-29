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
- Boats arrive and wait, up to `MaxBoats` of them.
- The gates may close at any time they are open. They may open only while the bridge is down.
- The bridge lifts only with the gates closed and a boat waiting. Under a lifted bridge, boats pass one at a time. The bridge comes down on its own step: nothing else happens in that step.
- `RoadSafe`, an invariant: whenever the bridge is up, the gates are closed.
- `BridgeBehindGates`, an action property: the bridge moves only while the gates are closed, before the move and after it.

Steps:

1. Run `./tla check 04-03-ex3`. Read the starter error: what does TLC say about a `Spec` that is `FALSE`?
2. Fill gaps g1 to g11 in `Drawbridge.tla`, then gap g1 in `Drawbridge.cfg`: the spec, `MaxBoats = 2`, both invariants and the action property.
3. Run the check until it passes with full coverage and the witness. The run also checks `MCDrawbridge.cfg` and `MCDrawbridge.raise.cfg`, which the course wrote: your drawbridge plus a hurried operator, who lowers the bridge and opens the gates in one step (`LowerAndOpen`), or closes the gates and lifts the bridge in one step. Your `BridgeBehindGates` must fail on both. Leave the `MCDrawbridge` files as they are.
4. Now the question this exercise is about. Would `RoadSafe` catch `LowerAndOpen`? Predict, then find out: in a copy, add `LowerAndOpen` to your own `Next` and run your own cfg. Why can the invariant not see it?

Hints: `HINTS.md`, under "04-03-ex3 hint 1" to "hint 3". The solution is in `solutions/chapters/04-stuttering/exercises/03-ex3-drawbridge/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

All three cfgs must meet their goals: "goal met: pass" for `Drawbridge.cfg`, and "goal met: property BridgeBehindGates" for the two `MCDrawbridge` cfgs.

Done when: `./tla check 04-03-ex3` prints "goal met: pass".
