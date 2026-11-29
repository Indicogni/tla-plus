---
id: rep-11
tier: rep
minutes: 10
revisit: 11-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-11 · Map it up

**Tier:** idiom rep. **Time:** about 10 minutes. AI is allowed for reps, as for Warm-up and Core practice; it will not make you faster at the thing a rep trains, and a rep it makes green by editing a cfg is not done.

`Countdown.tla` is the contract: a number of seconds that goes down to zero. `KitchenTimer.tla` is the device: two digits and a blinking colon. Show that the device is a countdown by writing the refinement mapping, the expression that reads the contract's `left` off the device's variables.

1. Run `./tla check drills/reps/11-map-it-up`. The starter maps `left` to `Start`, a number that never moves. TLC reports that `AbstractSpec` is violated, with a lasso. Every step of the device is a stuttering step of the contract, which is allowed. What is not allowed?
2. Fill gap g1 in `KitchenTimer.tla`: the number of seconds the display shows.
3. Run the check. `AbstractSpec` must hold, both actions must fire, and `AtZero` must be reached.

A wrong mapping is often rejected in the first state: TLC then names the violated part of the contract `Init`. Leave `Countdown.tla` as it is: changing the contract to fit the device is not a refinement.

Hints: `drills/HINTS.md`, under "rep-11 hint 1" to "hint 3". The solution is in `solutions/drills/reps/11-map-it-up/`; open it after you have an answer of your own. If this felt slow, revisit lesson 11-03.

Done when: `./tla check drills/reps/11-map-it-up` prints "goal met: pass".
