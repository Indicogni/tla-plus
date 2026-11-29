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

1. Run `./tla check 11-mx`. All four cfgs pass, because the starter's `PrintedOnce` is `TRUE`.
2. Fill gap g1 in `ReceiptPrinter.tla`: `PrintedOnce` states the shop's rule over `copies`.
3. Run the check and read the trace. Which part of the model lets the job arrive twice? There is no action called "duplicate".

The check also runs three course tests of your claim, all in `MCReceiptPrinter.tla`. In `MCReceiptPrinter.cfg` the printer skips an order it has already printed. That printer keeps the rule, so your `PrintedOnce` must pass there; a claim that forbids printing at all fails, because every order must still get its receipt. In `MCReceiptPrinter.half.cfg` the printer skips duplicates of every order but one, and `MCReceiptPrinter.other.cfg` runs it with the other order unlucky. That printer breaks the rule for one customer, so your `PrintedOnce` must fail on both; a claim about one order passes on one of them. Leave the four `MCReceiptPrinter` files as they are.

Hints: `HINTS.md`, under "11-mx hint 1" to "hint 3". The solution is in `solutions/chapters/11-refinement/exercises/mx-printed-once/`; open it after you have an answer of your own.

All four cfgs must meet their goals: "goal met: violation PrintedOnce" for `ReceiptPrinter.cfg`, `MCReceiptPrinter.half.cfg` and `MCReceiptPrinter.other.cfg`, and "goal met: pass" for `MCReceiptPrinter.cfg`. You are done when every cfg prints its "goal met" line and none prints "goal not met" or "starter state". The run's last line, "4 of 4 checks met their expected outcome", is no sign of that: the untouched starter prints it too. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 11-mx` prints "goal met: violation PrintedOnce".
