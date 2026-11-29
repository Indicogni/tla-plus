---
id: 08-05-ex1
tier: warm-up
minutes: 5
lesson: 08-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-05-ex1 · One key per payment

**Tier:** warm-up. **Time:** about 5 minutes.

The lesson's `NaiveRetry`, renamed: the client makes a new idempotency key for every try, and an order is charged twice.

1. Run `./tla check 08-05-ex1` and read the trace.
2. Fill gap g1: the key for order `o` on try `t` is the same on every try, and different for different orders.
3. Run the check until it passes with both witnesses, `PaidAfterRetry` and `AllPaid`.

One wrong answer gives every order the same key. Predict which claim catches it before you try it: `NoDoubleCharge`, `PaidMeansCharged`, or a witness?

Hints: `HINTS.md`, under "08-05-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/08-messages/exercises/05-ex1-one-key-per-payment/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 08-05-ex1` prints "goal met: pass".
