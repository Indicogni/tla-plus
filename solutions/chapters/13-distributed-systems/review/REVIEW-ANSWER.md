<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-review · Answer

**The flaw.** `GiveUp` lets a warehouse release stock after it has voted yes. A yes vote is a promise to do whatever the coordinator decides; after it, the warehouse no longer has the right to decide alone. If the coordinator then commits, which it may because it counted that yes, the other warehouses reserve while this one has released. That is what `Consistent` forbids.

**Why the teammate's cfg could not see it.** With `Warehouses = {w1}`, `Consistent` compares the only warehouse with itself, and a warehouse cannot be both reserved and released. The property was vacuous in that model, not false. "The logic is per warehouse" is the assumption that hid the bug: the logic is per warehouse, but the property is about pairs of warehouses. `StockReservation.fixed.cfg`, with two warehouses, reports the violation. Every shortest counterexample is made of the same seven steps: two holds, two tallies, a commit, one warehouse giving up and the other confirming. The order is TLC's pick, within limits: the give-up can come anywhere after that warehouse's hold, and in the trace `./tla` prints it comes before the tallies.

**The fix.** Delete `GiveUp` and its disjunct in `Next`, and set the teammate's cfg to two warehouses, as the solution files do. Both cfgs then pass, with every action firing and both witnesses reached. The timeout the teammate wanted already exists in the right place: `Abort` lets the coordinator give up while it is still collecting votes. A warehouse that has voted yes must wait for the decision. Restricting `GiveUp` to warehouses that have not voted yet also passes, but it adds nothing: that is `OutOfStock`.

**What the fix costs.** The incident comes back in its honest form. If the coordinator is slow after every warehouse has voted yes, the stock stays held until it answers. Two-phase commit blocks there; 13-01 shows the same state with a crashed coordinator. Making that rarer is an operations question (restart the coordinator, keep its decision on disk, as 13-01-ex2 does), not something a participant can fix alone.

**The follow-up.** The PR's last line plans "the same timeout for the payment hold". That is the same bug with money: a payment service that voted yes and then releases the hold on a timer can leave an order shipped and unpaid, or paid and cancelled. A review that stops at the diff misses it.

**A review comment.**

> `GiveUp` lets a warehouse release stock after it voted yes, and the coordinator may still commit on that vote, so one warehouse ends up reserved while another has released. I found it by running the spec with two warehouses: with one, `Consistent` can only compare a warehouse with itself, so the passing run said nothing. Please drop `GiveUp`, keep the coordinator's `Abort` as the timeout and check with two warehouses; stock then stays held while a slow coordinator decides, and the planned timeout on the payment hold has the same bug.
