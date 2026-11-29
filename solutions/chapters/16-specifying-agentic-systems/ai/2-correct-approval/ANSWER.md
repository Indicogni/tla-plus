<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-ai2 · Answer

**Verdict: correct.** Tag: `correct`. The claims the message makes hold, and it says honestly what it did not check. Correct means the claims hold. The design is not ready to ship until the harness derives the size from the amount; compare 16-04, labels versus origins.

**The evidence.**

- *The run.* TLC finds no violation of `TypeOK`, `LargeNeedsHuman` or `PaidOnce` with `Requests = {r1, r2}`. Every action fires, and the three witnesses are reached: a large refund paid, a large refund denied, a small refund paid. The approval path, the denial path and the automatic path all happen in the model.
- *Hand mutants.* Two broken versions are committed in `output/MCRefundDesk.tla`. In `SkipSpec`, a large refund goes straight to approved; `MCRefundDesk.skip.cfg` reports `LargeNeedsHuman` violated. In `TwiceSpec`, paying leaves the request approved, so it can be paid again; `MCRefundDesk.twice.cfg` reports `PaidOnce` violated. Each invariant catches the failure it is named for.
- *The mutation report.* The invariants kill the mutants that let a large refund through or pay twice. The survivors drop an action or make one impossible, which removes behaviors: a safety invariant cannot notice that, and coverage and the witnesses do. One survivor lets `Deny` fire at any stage, including after payment. It hurts no invariant here, since a denial after payment changes no money, and it is worth a sentence in a review: the spec allows a state, "paid, then denied", that the real system should not show.
- *The untested guess.* The message expects a third request to change nothing and says it did not check. `output/RefundDesk.three.cfg` in the solutions runs `Requests = {r1, r2, r3}`: no violation, every action fires, all three witnesses reached.

**What the evidence covers.** One model, two or three requests. The message's first caveat is the important one, and it is right: the size comes from the model's proposal, so a refund the model calls small is paid without a human, whatever its amount. No invariant over this spec can catch that, because the spec allows the model to propose either size. Fixing it means deriving the size from the amount in the harness, outside the model's control. The second caveat is also right: `Approve` is a free action, and the spec checks that a human clicked, not that they read.

**A verdict for the notes.** The refund spec holds what it claims: both invariants pass with full coverage and all three witnesses, each kills a hand-written broken version, and the result also holds with three requests. Its real limit is the one its message states: the model chooses the refund size, so large refunds are gated only if the model labels them large. I would not ship it until the harness derives the size from the amount, the same belief-instead-of-origin flaw as a label in 16-04.
