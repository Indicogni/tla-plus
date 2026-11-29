---
id: 16-05-ex3
tier: stretch
minutes: 40
lesson: 16-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-05-ex3 · Shared budget

**Tier:** stretch. **Time:** about 40 minutes.

Worker agents share one budget of model calls: `Budget = 3` for the whole team. The obvious design checks that some budget is left, then makes the call in a later step. With two workers, both can see one unit left and both can spend it. Your design reserves before it spends.

The requirement:

- An idle worker may reserve one unit, but only if a unit is neither spent nor already reserved by someone.
- A worker with a reservation makes its model call, which spends the reservation.
- A worker whose task is cancelled hands its reservation back unspent.
- When the whole budget is spent and nobody holds a unit, nothing else happens.
- `NeverOverspent`: the team never spends more than its budget, and never promises more than is left.

`SharedBudget.tla` names the variables, the actions and two witnesses; every body is a placeholder. You write the rest, including the cfg.

1. Run `./tla check 16-05-ex3`. Read the starter error.
2. Fill gaps g1 to g7 in `SharedBudget.tla`, then gap g1 in `SharedBudget.cfg`: the spec, `Workers = {w1, w2}` as model values, `Budget = 3`, and every invariant worth checking.
3. Run the check until it passes with full coverage and both witnesses. The check also runs two course cfgs: `MCSharedBudget.cfg` checks your design against the course's own statement of `NeverOverspent`, and `MCSharedBudget.overpromise.cfg` runs your `NeverOverspent` on a design that never overspends but promises the last unit twice, where it must be violated. Leave the `MCSharedBudget` files as they are.
4. Break it on purpose: drop the reservation from the guard of `Reserve` and confirm TLC catches it. Then add `SYMMETRY` over the workers in a second cfg, and say in `NOTES.md` why that is sound here and what it would hide if `w1` had priority.

Hints: `HINTS.md`, under "16-05-ex3 hint 1" to "hint 3". The solution is in `solutions/chapters/16-specifying-agentic-systems/exercises/05-ex3-shared-budget/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

All three cfgs must meet their goals: "goal met: pass" for `SharedBudget.cfg` and `MCSharedBudget.cfg`, and "goal met: violation NeverOverspent" for `MCSharedBudget.overpromise.cfg`.

Done when: `./tla check 16-05-ex3` prints "goal met: pass".
