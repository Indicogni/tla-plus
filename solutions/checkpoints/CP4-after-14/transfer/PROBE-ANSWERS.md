<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP4 transfer · Answers

Compare these with your first answers to the original prompts. The progress page shows delayed-transfer accuracy next to first-attempt accuracy; a probe you got right in the chapter and wrong here is the one to revisit.

**Probe 1** re-poses 13-01 b (two-phase commit with deadlock checking off). **Answer: w) Yes.**

The depots are two-phase commit participants and the order service is the coordinator. `DepotHold.safety.cfg` turns deadlock checking off, finds no violation of `NeverHalfShipped`, and reaches the witness `BlockedHolding`: a depot holding stock for a crashed service. So the blocked states are reachable, and every one of them was checked against the invariant. `DepotHold.cfg`, with deadlock checking on, reports the deadlock. Compare the two `model check:` lines: the run with deadlock checking on reports fewer distinct states, because it stopped at the first deadlock it met. A failing run's numbers describe how far TLC got, not the size of the model.

- x) Read the list of actions again: none lets a depot that holds release on its own. A depot that gave up after a timeout could release while the other ships, which is exactly why a two-phase commit participant blocks instead of guessing.
- y) `CHECK_DEADLOCK FALSE` changes what TLC reports, not where it looks. With it off, every reachable state is still visited and every invariant still checked, the blocked ones included. With it on, TLC stops at the first deadlock, and the invariant is still checked in every state it visited before that.

**Probe 2** re-poses 06-03 b (the coarse bank transfer). **Answer: y) Nothing about the till software.**

`CoarseRedeem.cfg` finds no violation, and reaches a state where one till redeemed and the other declined. `FineRedeem.cfg` models the two calls the till software makes and reports `PointsAddUp` violated: both tills read the full balance, both see enough points, both write back the balance minus one reward. Two rewards, one deduction. The coarse model was checked honestly, and it does tell you something: in a model of two tills and one account, tills whose check and deduction are one indivisible step keep the rule. It is a different program from the till software, one whose read and write cannot be separated.

- x) Every interleaving of the coarse steps, yes. The till software has a step the coarse model does not: the moment between the read and the write, when the other till can run.
- z) The coarse model includes two tills redeeming at the same time, in either order. What it leaves out is overlap inside one redemption, and the till software gets that whenever two calls from two tills interleave, at any load.
