---
id: 11-mx
tier: mixed
minutes: 15
lesson: 11-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-mx · Printed once

**Tier:** mixed. **Time:** about 15 minutes. Off the core clock: this is on the mastery path.

A till sends print jobs to a receipt printer over a network that can deliver a message more than once. The printer prints whatever job arrives. The shop's rule: no customer gets two receipts for the same order.

1. Run `./tla check 11-mx`. All three cfgs pass, because the starter's `PrintedOnce` is `TRUE`.
2. Fill gap g1 in `ReceiptPrinter.tla`: `PrintedOnce` states the shop's rule over `copies`.
3. Run the check and read the trace. Which part of the model lets the job arrive twice? There is no action called "duplicate".

The check also runs two course tests of your claim, both in `MCReceiptPrinter.tla`. In `MCReceiptPrinter.cfg` the printer skips an order it has already printed. That printer keeps the rule, so your `PrintedOnce` must pass there; a claim that forbids printing at all fails, because every order must still get its receipt. In `MCReceiptPrinter.half.cfg` the printer skips duplicates of every order but one. That printer breaks the rule for one customer, so your `PrintedOnce` must fail there. Leave the three `MCReceiptPrinter` files as they are.

Hints: `HINTS.md`, under "11-mx hint 1" to "hint 3". The solution is in `solutions/chapters/11-refinement/exercises/mx-printed-once/`; open it after you have an answer of your own.

All three cfgs must meet their goals: "goal met: violation PrintedOnce" for `ReceiptPrinter.cfg` and `MCReceiptPrinter.half.cfg`, and "goal met: pass" for `MCReceiptPrinter.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 11-mx` prints "3 of 3 checks met their expected outcome".
