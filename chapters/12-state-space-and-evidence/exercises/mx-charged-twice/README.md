---
id: 12-mx
tier: mixed
minutes: 15
lesson: 12-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-mx · Charged twice

**Tier:** mixed. **Time:** about 15 minutes.

Off the core clock: this is on the mastery path.

A payment provider calls the shop's webhook about each payment, and calls again whenever it is unsure the first call arrived. Two handler workers take calls. A worker checks that the payment is not done yet, then, in a separate step, charges the order and marks the payment done. The shop's rule, `ChargedOnce`: no order is charged twice.

1. Run `./tla check 12-mx` and read the trace. Which step happens between the first check and the first charge?
2. Fill gap g1 in `Webhook.tla`: one guard in `Check` that makes the rule hold, without merging `Check` and `Charge` into one step.
3. Run again. The check must pass with every action firing and both witnesses reached: `AllCharged`, so a guard that stops all checking does not count, and `BothBusy`, so a guard that lets only one worker work at a time does not count either.

Hints: `HINTS.md`, under "12-mx hint 1" to "hint 3". The solution is in `solutions/chapters/12-state-space-and-evidence/exercises/mx-charged-twice/`.

Done when: `./tla check 12-mx` prints "goal met: pass".
