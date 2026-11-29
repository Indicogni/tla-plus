<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# CP4 transfer · Two old questions in new clothes

**Time:** about 5 minutes. No tools. Each probe is a prediction you have already made once, in an earlier chapter, with the surface changed. Commit to an answer and a confidence (60, 75 or 90 %) before you open the answers.

**Probe 1.** An order service asks two depots to hold stock; each holds or refuses. If both hold, it tells both to ship, otherwise both to release. It may crash at any moment, for good. With deadlock checking off, does `NeverHalfShipped` (never one depot shipping while the other releases) hold in every reachable state, the blocked ones included?

- w) Yes. A blocked depot is stuck, but no depot ships while the other releases.
- x) No. A depot that has held for long enough gives up and releases, while the other one ships.
- y) TLC cannot say: with deadlock checking off it skips the states where nothing can happen.

Your answer: ________  Confidence: 60 / 75 / 90 %

**Probe 2.** Two tills redeem against one loyalty account with points for one reward. A teammate's model, `CoarseRedeem`, checks the balance and deducts the cost in one step, and TLC finds no violation of "every reward handed out was paid for". The till software reads the balance in one call and writes back that balance minus the cost in the next. What does the pass tell you about the till software?

- x) That it is correct: TLC tried every interleaving of the two tills.
- y) Nothing: TLC checked a program whose check and deduction are one step, and the till software's are two.
- z) That it is correct as long as two customers do not redeem at the same moment.

Your answer: ________  Confidence: 60 / 75 / 90 %

Answers: `solutions/checkpoints/CP4-after-14/transfer/PROBE-ANSWERS.md`.
