<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-review · Answer

**The flaw.** The storefront shows whatever status it processed last, so a status that arrives late overwrites a newer one: "shipped" is shown, then "packed" arrives and replaces it. The bus is a set and delivers in any order. The teammate's state constraint, `OneEventInFlight`, hid this. It removed every state with two events on the bus, and only those states can reorder.

**How TLC shows it.** `OrderTracking.fixed.cfg`, the same check without the constraint, reports a violation of `NeverBackwards`: the warehouse emits "packed" and "shipped", the storefront processes "shipped", then "packed", and the customer sees the order go backwards. The teammate's sentence "the warehouse emits events one after another anyway" is true and beside the point. Emitting in order says nothing about arriving in order, and the constraint bounded the bus, not the warehouse.

**The fix.** In `Process(s)`, show `s` only if it is further along than what is shown now: `shown' = IF Rank(s) > Rank(shown) THEN s ELSE shown`. The event still leaves the bus either way. Then delete `CONSTRAINT OneEventInFlight` and its comment from the teammate's cfg. Both cfgs pass with every action firing and `ShowsDelivered` reached, and the solution's `OrderTracking.cfg` has no constraint. A fix that keeps the constraint would leave the teammate's cfg passing for the wrong reason, and the next change to the storefront would be checked against a bus that never reorders.

**Fixes that do not count.** The course's `MCOrderTracking.cfg` rejects three that pass the teammate's two cfgs. Setting `best' = Rank(s)` makes the observer follow the display, so `NeverBackwards` can never fail; `DisplayNeverBackwards`, which reads `shown` directly, still does. An `Emit` that replaces the bus, or one that waits until the bus is empty, keeps two events from ever being in flight, which moves the teammate's constraint into the spec; the witness `TwoInFlight` is not reached. No cfg can check that the constraint is gone from the teammate's cfg, because a constraint only removes states: that part of the review is read, not run. The three wrong fixes are committed as `MCWrongFixes.tla` in this folder, with one cfg each.

**A review comment.**

> The storefront overwrites the displayed status with whatever it processed last, so "packed" arriving after "shipped" makes the order go backwards for the customer. I found it by running the same check without `OneEventInFlight`: TLC's trace has two events on the bus and processes the newer one first, which the constraint had removed from the check. Please show a status only if it ranks above the current one, and drop the constraint, because two events in flight is exactly the case a message bus creates.
