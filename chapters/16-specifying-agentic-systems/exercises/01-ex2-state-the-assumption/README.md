---
id: 16-01-ex2
tier: core
minutes: 8
lesson: 16-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-01-ex2 · State the assumption

**Tier:** core. **Time:** about 8 minutes.

A different loop from the lesson's. A coding agent fixes a failing test: the model writes a patch, the test suite runs it, a passing patch is merged, and a failing one goes back to the model with the test output. There is no limit on attempts. `FixLoop.tla` has the loop; the assumption that makes it stop, and the cfg that checks it, are yours.

1. Run `./tla check 16-01-ex2`. All three cfgs report a lasso: under `FairSpec`, the model can write failing patches forever.
2. Fill gap g1 in `FixLoop.tla`: `FixSpec` is `FairSpec` plus one fairness condition, `WF` or `SF`, on an action. `Next` may not have the action you need; you can define it inside the gap. Write in a comment why you believe a real model satisfies this assumption.
3. Fill gap g1 in `FixLoop.cfg`: check `EventuallyMerged` under your `FixSpec`, with `Patches = {"passing", "failing"}` and `TypeOK`.
4. The check also runs two course cfgs. Leave both as they are. `FixLoop.grader.cfg` checks your `FixSpec` in the same world as yours. `FixLoop.nofix.cfg` checks it in a world where every patch fails: there, an assumption about the model asks for nothing, so `EventuallyMerged` must still be violated. A `FixSpec` that demands the merge outright, such as `FairSpec /\ <>(phase = "merged")`, leaves that world with no behaviors at all and passes, so it misses the goal.

Ask first which step the model's choice lives in. It is not the step that merges.

Hints: `HINTS.md`, under "16-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/16-specifying-agentic-systems/exercises/01-ex2-state-the-assumption/`; open it after you have a passing answer of your own.

All three cfgs must meet their goals: "goal met: pass" for `FixLoop.cfg` and `FixLoop.grader.cfg`, and "goal met: property EventuallyMerged" for `FixLoop.nofix.cfg`.

Done when: `./tla check 16-01-ex2` prints "goal met: pass".
