---
id: 06-03-ex1
tier: warm-up
minutes: 5
lesson: 06-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-03-ex1 · One-step debit

**Tier:** warm-up. **Time:** about 5 minutes.

`CoarseBankTransfer.tla` is the lesson's coarse model, with the debit missing. Here the database changes a balance in one indivisible operation, so a debit is one step.

1. Run `./tla check 06-03-ex1`. Read the starter's deadlock: which state is it in, and why can nothing happen?
2. Fill gap g1: in one step, `Debit(t)` takes `Amount[t]` out of the payer's account, `From[t]`, and moves the transfer on to `"credit"`. `Credit(t)`, just below, is the mirror image.
3. Before you run it, write down one trace of lesson 06-03's `BankTransfer` that this model cannot produce, and why not.
4. Run the check. It should pass, with both witnesses reached. The cfg also checks `RightBalances`: at the end, each account holds what it should.

The witness `BothInFlight` matters: it shows that both transfers really are in the middle at the same moment. A model that ran them one after the other would pass for a much less interesting reason.

Hints: `HINTS.md`, under "06-03-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/06-concurrency-is-interleaving/exercises/03-ex1-one-step-debit/`; open it after you have an answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 06-03-ex1` prints "goal met: pass".
