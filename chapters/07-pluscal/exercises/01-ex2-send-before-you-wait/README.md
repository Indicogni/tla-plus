---
id: 07-01-ex2
tier: core
minutes: 8
lesson: 07-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07-01-ex2 · Send before you wait

**Tier:** core. **Time:** about 8 minutes.

An expense claim needs every manager's approval before it is paid. In `ExpenseApproval.tla`, a clerk sends the claim, waits for the approvals and pays; each manager waits for the claim and approves it. The algorithm reads like the story. The cfg keeps deadlock checking on, and the translation has `Terminating`.

1. Before you run anything, write down two predictions. First: what are the translation's `ProcSet` and the initial value of `pc`, with one clerk named `"clerk"` and managers `m1` and `m2`? Second: does TLC report a deadlock, given that `Terminating` is there?
2. Run `./tla check 07-01-ex2`. Then open the translation and check both predictions against `ProcSet`, `Init` and the action `Submit`.
3. Read the trace's last state, and for each process find the label it is at and the condition that label waits for. Who could make that condition true, and why can't they?
4. Fill gap g1: fix the clerk so that the claim goes out, the clerk waits for every approval, and only then pays. Keep the labels `Submit` (the send) and `Pay` (the payment); you may add a label. Delete the `\* GAP` markers. Change only the clerk: the managers, the variables' initial values and the cfg stay as they are.
5. Run the check again.

The cfg also checks three requirements, defined below the translation: the claim is paid only once every manager has approved it, a manager approves only a claim that was sent, and the claim goes out in the clerk's `Submit` step. A "fix" that deletes a wait, or starts with the claim already sent, fails one of them.

Hints: `HINTS.md`, under "07-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/07-pluscal/exercises/01-ex2-send-before-you-wait/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or the witness `Paid` is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 07-01-ex2` prints "goal met: pass".
