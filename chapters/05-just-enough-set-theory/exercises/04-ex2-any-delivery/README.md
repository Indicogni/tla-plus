---
id: 05-04-ex2
tier: core
minutes: 8
lesson: 05-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-04-ex2 · Any delivery

**Tier:** core. **Time:** about 8 minutes.

The teammate's storeroom from the lesson, now with the ledger and two variables that remember the most recent delivery: `last`, the size the driver offered, and `back`, the units the driver carried back. `Deliver` still picks its size with `CHOOSE`, and still guards on room for one unit.

The storeroom has a new rule, which the lesson's `AnyDelivery` does not follow: a driver may offer any size from 1 to `MaxDelivery`, and when an offer does not all fit, the bin takes what fits and the driver carries the rest back. A full bin is not offered anything: `Deliver` is not enabled there. The cfg checks that with `NeverAllBack`: no delivery sends the whole offer back. `NoEmptyOffer` checks that no offer is of zero units.

1. Run `./tla check 05-04-ex2`. All three cfgs pass, and nothing is over capacity. That is the trap from the lesson.
2. Change `Deliver` (gap g1) so that every offer size can arrive. Run the check and read the trace.
3. Then make the bin take only what fits: the shelves and the ledger gain that many units, `last` records the offer, and `back` records what went back. Delete the `\* GAP` marker on the first line of `Deliver` when you are done.
4. Run the check until `InventoryLedger.cfg` passes with every action firing and the witness reached: an offer of one unit.

The check also runs two course cfgs, each a claim that a correct storeroom must break. `InventoryLedger.fulldelivery.cfg` claims that no offer is ever `MaxDelivery` units; `InventoryLedger.carryback.cfg` claims that the driver never carries anything back. Leave both files as they are.

Hints: `HINTS.md`, under "05-04-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/05-just-enough-set-theory/exercises/04-ex2-any-delivery/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

All three cfgs must meet their goals, each in its own block of output: "goal met: pass" for `InventoryLedger.cfg`, "goal met: violation NoFullDelivery" for `InventoryLedger.fulldelivery.cfg` and "goal met: violation NothingCarriedBack" for `InventoryLedger.carryback.cfg`. Read each block's goal line, not only the last line.

Done when: `./tla check 05-04-ex2` prints "goal met: pass".
