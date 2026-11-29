---
id: 16-02-ex2
tier: core
minutes: 8
lesson: 16-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-02-ex2 · Approve this call

**Tier:** core. **Time:** about 8 minutes.

One step past the lesson. In `PayApproval.tla`, a request to pay carries an amount, and the human approves it with the amount on screen. The approval is tied to the call, as the lesson asked. But the model may correct a pending call's amount before it runs, and the teammate keeps the approval when it does: same call, they reason. Their cfg passes.

1. Run `./tla check 16-02-ex2`. `PayApproval.cfg` passes, `./tla` says `Amend` never fires, and TLC warns that your invariant is a constant. Before reading on, say why `Amend` cannot fire in that model.
2. Fill gap g1 in `PayApproval.tla`: `PaidAsApproved`, every risky tool run in `audit` was approved for the call that asked for it, and ran with the amount the human approved.
3. Fill gap g1 in `PayApproval.cfg`: a model big enough to show what `Amend` allows, with `TypeOK`, `WithinBudget` and `PaidAsApproved`. Name the bug first, then find the smallest constants that contain it; it is not the constant the lesson raised.
4. The check also runs two course cfgs. Leave the `MCPayApproval` files as they are. `MCPayApproval.cfg` is a correct design that sends a corrected payment back to the human and pays two amounts in one run: your invariant must pass there. `MCPayApproval.sticky.cfg` is the lesson's sticky approval with a single amount: your invariant must catch it.

Hints: `HINTS.md`, under "16-02-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/16-specifying-agentic-systems/exercises/02-ex2-approve-this-call/`; open it after you have a passing answer of your own.

All three cfgs must meet their goals: "goal met: violation PaidAsApproved" for `PayApproval.cfg` and `MCPayApproval.sticky.cfg`, and "goal met: pass" for `MCPayApproval.cfg`.

Done when: `./tla check 16-02-ex2` prints "goal met: violation PaidAsApproved".
