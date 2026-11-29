---
id: rep-03
tier: rep
minutes: 10
revisit: 05-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-03 · Type a function

**Tier:** idiom rep. **Time:** about 10 minutes. AI is allowed for reps, as for Warm-up and Core practice; it will not make you faster at the thing a rep trains, and a rep it makes green by editing a cfg is not done.

A teammate built the bike racks with no check for a free slot and says it does not matter. You are going to settle it with a type, not an argument.

1. Run `./tla check drills/reps/03-type-a-function`. Both cfgs pass, and TLC warns about `TypeOK`. Read the warning: what does TLC think of an invariant that is `TRUE`?
2. Fill gap g1 in `BikeRacks.tla`: the type of each variable. `parked` is a function from platforms to bike counts; a rack holds at most `Slots` bikes.
3. Run the check. In `BikeRacks.cfg`, five riders and four slots, your `TypeOK` must catch the overflow. `BikeRacks.grader.cfg`, the course's check, runs the same five riders on racks built with the free-slot check (`CheckedSpec`): no rack can overflow there, so your `TypeOK` must pass, with a rack full. Leave that file as it is.

A type that says only "some number" finds nothing in the first cfg. A type one slot too tight fails the second, and so does a type that bounds `riding` by `Slots`.

Hints: `drills/HINTS.md`, under "rep-03 hint 1" to "hint 3". The solution is in `solutions/drills/reps/03-type-a-function/`; open it after you have an answer of your own. If this felt slow, revisit lesson 05-02.

Done when: `./tla check drills/reps/03-type-a-function` prints "goal met: violation TypeOK" for `BikeRacks.cfg` and "goal met: pass" for `BikeRacks.grader.cfg`.
