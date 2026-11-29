---
id: 12-05-ex3
tier: stretch
minutes: 40
lesson: 12-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-05-ex3 · Commit by induction

**Tier:** stretch. **Time:** about 40 minutes.

Off the core clock: this is on the mastery path. Blank page, cfg included.

`TwoPhaseCommit.tla` is the chapter's spec, unchanged. `Consistent` holds in every reachable state with three participants. Your job is an inductive invariant `IndInv` that implies it, and the cfg that checks one step from every typed state satisfying it.

1. Run `./tla check 12-05-ex3`. Your cfg is empty for now, and TLC stops: nothing says where behaviors start, which is the whole question of an induction check. The course's `MCTwoPhaseCommit.grader.cfg` starts from `IndInit == TypeOK /\ IndInv`, and with `IndInv == TRUE` an initial state already breaks `Consistent`.
2. Write your cfg in gap g1 of `MCTwoPhaseCommit.cfg`: the induction check, with a comment on deadlock checking. Its witness `StartsCommitted` is a committed transaction among the starting states, which only a check that starts from `IndInit` reaches.
3. Write `IndInv` in gap g1 of `MCTwoPhaseCommit.tla`. Start with `Consistent` alone, read the counterexample to induction, and add one conjunct per round. Each conjunct should relate a variable to the message that explains its value.
4. Stop when all three cfgs pass. `MCTwoPhaseCommit.reach.cfg` checks that `IndInv` allows every reachable state.

Then compare the distinct count of the induction check with that of `specs/TwoPhaseCommit.n3.cfg`, and explain the difference or the lack of one.

Hints: `HINTS.md`, under "12-05-ex3 hint 1" to "hint 3". The solution is in `solutions/chapters/12-state-space-and-evidence/exercises/05-ex3-commit-by-induction/`.

All three cfgs must meet their goals: the line below appears once for each.

Done when: `./tla check 12-05-ex3` prints "goal met: pass".
