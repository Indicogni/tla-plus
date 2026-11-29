---
id: 12-03-ex1
tier: warm-up
minutes: 5
lesson: 12-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-03-ex1 · Not every worker is alike

**Tier:** warm-up. **Time:** about 5 minutes.

`TaskBoardRoles.tla` is the board with roles: the task `Release` must never be held by a junior. The copy has a known bug, marked in `Claim`, and the team wants the bug visible in every check until it is fixed. `MCTaskBoardRoles.tla` holds the symmetry set the cfgs use, copied from the plain board.

1. Run `./tla check 12-03-ex1`. Two cfgs run. The course's grader, with a different junior and a different `Release`, finds the bug. Your cfg does not. Why not?
2. Fill gap g1 in `MCTaskBoardRoles.tla`: a symmetry set that permutes only workers that no constant, action or property tells apart.
3. Run again. The bug must show in both cfgs.

Do not fix the bug in `Claim`. The exercise is about the check, not the board.

A symmetry set of one-element permutations would also keep the bug visible, and buy nothing. Aim for the largest set that is still sound.

Hints: `HINTS.md`, under "12-03-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/12-state-space-and-evidence/exercises/03-ex1-not-every-worker-is-alike/`.

Both cfgs must meet their goals: "goal met: violation ReleaseBySenior" for `MCTaskBoardRoles.cfg` and for `MCTaskBoardRoles.grader.cfg`.

Done when: `./tla check 12-03-ex1` prints "goal met: violation ReleaseBySenior".
