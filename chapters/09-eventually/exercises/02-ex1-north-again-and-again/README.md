---
id: 09-02-ex1
tier: warm-up
minutes: 5
lesson: 09-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-02-ex1 · North, again and again

**Tier:** warm-up. **Time:** about 5 minutes.

The lighthouse from lesson 09-02, with the harbour master's requirement: "ships must see the beam point north again and again, for as long as the light runs." Someone wrote it as `<>[](On /\ North)`, and TLC refutes it.

1. Run `./tla check 09-02-ex1`. Read the lasso: where is the stem, where is the loop, and in how many states of the loop does the beam point north?
2. Read the requirement again, then the table in lesson 09-02. Which row says "again and again"?
3. Change the operators in gap g1. Leave the state predicate `On /\ North` as it is.
4. Run the check again. `Lighthouse.live.cfg` must pass. `MCLighthouse.jammed.cfg` runs a beam that points north once and jams at east, `MCLighthouse.dark.cfg` a lens that turns for ever with the lamp never lit, and `MCLighthouse.blink.cfg` a lamp that goes off whenever the beam faces north; your property must fail on all three.

A property that is true once is not true again and again, and a beam nobody can see is not a beam. The three broken lighthouses are how the course tells these apart.

All four cfgs must meet their goals: "goal met: pass" for `Lighthouse.live.cfg`, and "goal met: property SweepsNorth" for `MCLighthouse.jammed.cfg`, `MCLighthouse.dark.cfg` and `MCLighthouse.blink.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Hints: `HINTS.md`, under "09-02-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/09-eventually/exercises/02-ex1-north-again-and-again/`; open it after you have a passing answer of your own.

Done when: `./tla check 09-02-ex1` prints "goal met: pass".
