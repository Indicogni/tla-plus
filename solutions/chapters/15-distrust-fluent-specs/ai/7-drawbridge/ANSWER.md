<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 15-ai7 · Answer

**Verdict: correct.** The message's claims are true, and its "not checked" paragraph is accurate.

**Evidence, sentence by sentence.**

- "No violation of `TypeOK` or `NoCarOnRaisedBridge`" with `MaxCars = 2`: confirmed by `./tla check 15-ai7`.
- "All five actions fire" and "both witnesses are reached": confirmed by the coverage and witness lines.
- "Not checked: ... liveness": accurate. `output/MCDrawbridge.live.cfg` in this folder checks "the bridge clears" (`cars > 0 ~> cars = 0`) on the unchanged spec: TLC reports it violated by a behavior that stutters with a car on the bridge, and warns that there is no fairness.

**The mutant that breaks the rule most directly** is "`CarOn`, guard 1 replaced by `TRUE`": a car drives on while the bridge is up. `NoCarOnRaisedBridge` kills it. The other kills are `TypeOK`'s, for mutants that push `cars` out of `0..MaxCars`.

**The survivors.**

- The dropped disjuncts and the two frame mutants of `CarOn` (whose added conjunct `cars' = cars` contradicts `cars' = cars + 1`, so `CarOn` never fires) remove behaviors. Coverage catches each of them, and so do the witnesses: no cars means no `FullBridge`, no `Raise` means no `BoatUnder`. Without `CarOff`, the bridge fills and nothing can happen next; `output/MCDrawbridge.nocaroff.cfg` reports that deadlock.
- "`Init`, literal 0 -> 1" starts with a car on the lowered bridge. That is a legitimate starting state, and the rule holds from it. The requirement does not mind.
- "`CarOff`, literal 0 -> 1" keeps the last car on the bridge for ever: the bridge never raises again once a car has driven on. This one matters to a bridge operator and not to the safety rule. `output/MCDrawbridge.laststays.cfg` runs the item's own checks on it: no violation, every action fires, both witnesses reached. No invariant can tell it apart, because the mutant only removes behaviors. A liveness property under fairness can, or a witness with a history variable (below); the message says liveness was not checked.

**Outside the report.** The report ran twelve mutants, and none of them changes a guard of `Raise`, `BoatPasses` or `Lower`. On a copy of the spec, `Raise` with `cars = 0` replaced by `TRUE` is killed by `NoCarOnRaisedBridge`. `BoatPasses` with `bridge = "up"` replaced by `TRUE` (a boat passes under the lowered bridge) and `Lower` with `boatPassed` replaced by `TRUE` (the bridge comes down with no boat through) pass every check the item runs. The rule is about cars, so the requirement as stated does not mind; a review should still say that nothing here checks the boats.

**Do the witnesses need the real work?** Each one does: a bridge that never lets a car on cannot reach `FullBridge`, and one that never raises cannot reach `BoatUnder`. Neither needs the interaction the rule is about, a raise *after* cars have left; the last survivor shows that gap. A witness such as "a boat has passed after a car crossed" would need a history variable. That is a limit of the evidence, worth one line in the review, and not a flaw in what the message claims.

**Three pieces of evidence for a review.** Coverage is full; `NoCarOnRaisedBridge` kills the car-on-a-raised-bridge mutant; and every survivor in the report is either caught by coverage, a witness or deadlock checking, or is a liveness question the message explicitly left out.
