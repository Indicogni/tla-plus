---
id: 08-02-ex2
tier: core
minutes: 8
lesson: 08-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-02-ex2 · Credit once

**Tier:** core. **Time:** about 8 minutes.

The lesson's ledger, with two top-ups (`N = 2`): the network may hand a top-up over again, and the ledger credits it again. Make the ledger idempotent: crediting a top-up twice must have the same effect as crediting it once.

1. Run `./tla check 08-02-ex2` and read the trace for `DepositLink.cfg`, the first block.
2. Change gap g1 so that `Credit` credits a top-up only the first time it arrives. `IgnoreDuplicate`, already written, handles every later copy. The ledger may read `credits` and the top-up it receives, not the app's `sent`.
3. Run the check until it passes with the witness `AllCredited` and `Send`, `Credit` and `IgnoreDuplicate` all firing.

The check also runs `MCDepositLinkGrader.cfg`, the course's own test of your ledger with three top-ups: no top-up is credited twice, and a top-up not yet credited can always be credited when it arrives. A ledger that reads `sent`, or that credits only the newest top-up in flight, can strand an older one and still reach `AllCredited` along another order; this test catches that. It cannot see which variables `Credit` reads, so a read of `sent` that changes nothing passes, and is still not an answer. Leave that file and `MCDepositLinkGrader.tla` as they are. Both cfgs must print "goal met: pass".

Fix the ledger, not the network: the message must stay in the set. If you try a fix that takes it out, TLC reports a deadlock. Before you undo it, work out why: which state has no step left, and which action would have taken one?

Hints: `HINTS.md`, under "08-02-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/08-messages/exercises/02-ex2-credit-once/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 08-02-ex2` prints "goal met: pass".
