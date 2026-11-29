---
id: 12-01-ex2
tier: core
minutes: 8
lesson: 12-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-01-ex2 · No task left behind

**Tier:** core. **Time:** about 8 minutes.

The team's board, with three workers and three tasks. The safety check, `MCTaskBoard.cfg`, already passes with symmetry. You write the liveness half: the property, and the specification its cfg checks.

1. Run `./tla check 12-01-ex2`. Three cfgs run. The liveness cfg and the course's `TaskBoard.grader.cfg` both pass, because `NoTaskStuck` is `[]TRUE` for now, which nothing can violate.
2. Fill gap g1 in `TaskBoard.tla`: every task that is in progress eventually stops being in progress. `P ~> Q` is read "P leads to Q": whenever `P` holds, `Q` holds then or later.
3. Run again with `SPECIFICATION Spec`, and read the lasso. Then fill gap g1 in `TaskBoard.live.cfg` with the specification that rules that lasso out. `TaskBoard.tla` already defines it.
4. Run again. Your property must pass in `TaskBoard.live.cfg` and fail in `TaskBoard.grader.cfg`, which checks it without fairness. Leave the grader cfg as it is.

Do not add `SYMMETRY` to the liveness cfg. The safety cfg may keep it; 12-03 shows why the liveness one may not.

Hints: `HINTS.md`, under "12-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/12-state-space-and-evidence/exercises/01-ex2-no-task-left-behind/`.

All three cfgs must meet their outcomes: "expected outcome met: pass" for `MCTaskBoard.cfg`, which has no goal, "goal met: property NoTaskStuck" for `TaskBoard.grader.cfg`, and "goal met: pass" for `TaskBoard.live.cfg`.

Done when: `./tla check 12-01-ex2` prints "goal met: pass".
