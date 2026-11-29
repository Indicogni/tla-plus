<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP4 transfer · Two old questions in new clothes

**Time:** about 5 minutes. No tools. Each probe is a prediction you have already made once, in an earlier chapter, with the surface changed. Commit to an answer and a confidence (60, 75 or 90 %) before you open the answers.

**Probe 1.** An order needs stock from two depots. The order service asks both to hold stock; each depot holds or refuses. If both hold, the service tells both to ship; otherwise it tells both to release. The service may crash at any moment and never comes back. The model's actions are all there is: a depot may `Hold` or `Refuse`; the service may `DecideShip` once both hold or `DecideRelease` once one refuses; a holding depot may `Ship` after the word to ship or `Release` after the word to release; and the service may `Crash`. TLC checks the invariant `NeverHalfShipped` ("never one depot shipping while the other releases") twice: once with deadlock checking on, once with `CHECK_DEADLOCK FALSE`. Does `NeverHalfShipped` hold in every reachable state, including the states where a depot sits holding stock for a service that has crashed?

- w) Yes. A blocked depot is stuck, but no depot ships while the other releases.
- x) No. A depot that has held for long enough gives up and releases, while the other one ships.
- y) TLC cannot say: with deadlock checking off it skips the states where nothing can happen, and with it on it stops at the first of them.

Your answer: ________  Confidence: 60 / 75 / 90 %

**Probe 2.** Two tills redeem a reward against one loyalty account that holds enough points for one reward. A teammate's model, `CoarseRedeem`, checks the balance and deducts the cost in one step, and TLC finds no violation of "every reward handed out was paid for". The till software does it in two calls: one reads the balance, the next writes back the balance it read minus the cost. What does the model's pass tell you about the till software?

- x) That it is correct: TLC tried every interleaving of the two tills.
- y) Nothing about the till software: TLC checked a program whose check and deduction are one indivisible step, and the till software's are not.
- z) That it is correct as long as two customers do not redeem at the same moment.

Your answer: ________  Confidence: 60 / 75 / 90 %

Answers: `solutions/checkpoints/CP4-after-14/transfer/PROBE-ANSWERS.md`.
