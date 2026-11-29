---
id: 07-04-ex2
tier: core
minutes: 8
lesson: 07-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07-04-ex2 · Two calls, no race

**Tier:** core. **Time:** about 8 minutes.

Two top-ups move money from a gift card to an app wallet at once. `WalletTopUp.tla` models each top-up in three steps: read the card balance, write it back minus the amount, credit the wallet. That loses money, the way the lesson's transfers did.

The card service has a call that subtracts an amount in one go; nobody needs to read the balance first. The wallet is a different service, so the credit stays a separate call.

1. Run `./tla check 07-04-ex2`. Two cfgs run: read the counterexample from `WalletTopUp.cfg`. `WalletTopUp.twosteps.cfg` is the course's check of the task's shape, and fails on the starter because a top-up still has a `Read` step.
2. Fill gap g1: rewrite the debit so that a top-up takes exactly two steps, labelled `Debit` and `Credit`, and no money is made or lost. Delete the `\* GAP` markers. The `Credit` label below the gap stays as it is.
3. Run the check again. Then answer in one sentence: what can the other top-up see between your `Debit` and `Credit`, and why does it not matter?

Both cfgs' `@coverage` lines name `Debit` and `Credit`, so both labels must exist and fire, and `TwoSteps` in the second cfg says they are the only two. Leave the cfgs and `TwoSteps` as they are.

Hints: `HINTS.md`, under "07-04-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/07-pluscal/exercises/04-ex2-two-calls-no-race/`; open it after you have a passing answer of your own.

If TLC finds no violation but `Debit` or `Credit` never fires or the witness `BothDone` is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 07-04-ex2` prints "2 of 2 checks met their expected outcome".
