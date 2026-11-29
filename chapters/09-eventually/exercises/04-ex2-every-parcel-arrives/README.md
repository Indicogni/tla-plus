---
id: 09-04-ex2
tier: core
minutes: 8
lesson: 09-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-04-ex2 · Every parcel arrives

**Tier:** core. **Time:** about 8 minutes.

A courier loads two parcels from the depot into a van, one at a time, and delivers them in any order. The depot manager wants every parcel delivered, and assumes something about a courier who still has work to do. You write both.

1. Run `./tla check 09-04-ex2`. All three cfgs pass, because the property is `TRUE`.
2. Fill gap g2, `EveryParcelDelivered`: for every parcel, a temporal formula. Run the check: `Courier.live.cfg` should now fail. Read how its trace ends.
3. Fill gap g1: `Spec`, with the assumption. Write it as fairness, not as the property you are checking: a `Spec` that assumes "every parcel arrives" makes every check of it pass and tells you nothing. Write a comment above it saying, in words the depot manager would accept, what it assumes.
4. Run the check. `Courier.live.cfg` must pass. `MCCourier.cfg` runs the same courier with no assumption at all, and `MCCourier.careless.cfg` a courier who loads both parcels, delivers one and then never delivers again, resting with the other in the van; your property must fail on both.

`MCCourier.tla` is the course's check. Leave it as it is.

All three cfgs must meet their goals: "goal met: pass" for `Courier.live.cfg`, and "goal met: property EveryParcelDelivered" for `MCCourier.cfg` and `MCCourier.careless.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Hints: `HINTS.md`, under "09-04-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/09-eventually/exercises/04-ex2-every-parcel-arrives/`; open it after you have a passing answer of your own.

Done when: `./tla check 09-04-ex2` prints "goal met: property EveryParcelDelivered".
