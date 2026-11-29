---
id: 06-05-ex2
tier: core
minutes: 8
lesson: 06-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-05-ex2 · Same order

**Tier:** core. **Time:** about 8 minutes.

`LockedTransfer.tla` is the lesson's model: two transfers in opposite directions, each taking two account locks one at a time, payer first. TLC reports a deadlock, and this time it is a real one.

1. Run `./tla check 06-05-ex2`. Read the deadlock trace: who holds which lock, and who waits for what?
2. Fill gap g1: `First(t)` and `Second(t)` say which lock transfer `t` takes first and second. Change them so that every transfer takes the two locks in the same order, whichever way its money goes.
3. Run the check until it passes, with every action firing and both witnesses reached. Deadlock checking stays on: do not touch the cfg.
4. In one sentence: why can two transfers that lock in the same order never each hold what the other one needs?

Hints: `HINTS.md`, under "06-05-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/06-concurrency-is-interleaving/exercises/05-ex2-same-order/`; open it after you have an answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 06-05-ex2` prints "goal met: pass".
