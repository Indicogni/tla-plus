---
id: 15-04-ex2
tier: core
minutes: 8
lesson: 15-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-04-ex2 · When the AI is right

**Tier:** core. **Time:** about 8 minutes.

A teammate's `Garage.tla` drives a car park's "FULL" sign from a count. An AI reviewer left this comment, quoted here as part of the task:

> `Leave(c)` only checks that `c` is a car, not that it is inside. If the exit barrier registers the same car twice, the count drifts: `c1` enters (count 1), `c1` leaves (count 0), `c1` "leaves" again (count -1), then `c2` enters (count 0, with one car inside). The sign will read wrong for the rest of the day. Suggested fix: guard `Leave(c)` with `c \in inside`.

In 15-04 the review was wrong. Test this one the same way, and be ready for a different answer.

1. Run `./tla check 15-04-ex2`. The replay on the real garage stops on a constant with no value.
2. Fill gap g1 in `ClaimData.tla`: the review's trace, one record per step, such as `[a |-> "Enter", c |-> c1]`.
3. Fill gap g1 in `MCClaimReal.cfg`: replay the claim on the real garage (`ScriptSpec`), give the constants values (the cars are model values, and `ClaimData` names them too), and check both `CountMatches` and `ClaimRunsOut`. Keep deadlock checking on.
4. Run the check and read all three blocks. `MCClaimReal.ends.cfg` replays your script on the real garage without `CountMatches`: it must run to the end and finish where the review does, with `c2` inside and the count at zero, which shows your script is the review's. `MCClaimFixed.cfg` replays it on `GarageFixed.tla`, the garage with the review's guard: there it must get stuck. Leave `MCClaimReal.ends.cfg`, the `MCClaimFixed` files and `GarageFixed.tla` as they are.

Hints: `HINTS.md`, under "15-04-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/15-distrust-fluent-specs/exercises/04-ex2-when-the-ai-is-right/`; open it after you have an answer of your own.

All three cfgs must meet their goals: "goal met: violation CountMatches" for `MCClaimReal.cfg`, "goal met: violation EndsAsReviewed" for `MCClaimReal.ends.cfg`, and "goal met: deadlock" for `MCClaimFixed.cfg`.

Done when: `./tla check 15-04-ex2` prints "goal met: violation CountMatches".
