---
id: 13-01-ex2
tier: core
minutes: 8
lesson: 13-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-01-ex2 · Bring the coordinator back

**Tier:** core. **Time:** about 8 minutes.

In the lesson the coordinator crashes and never returns, and the participants that voted yes wait forever. Real coordinators get restarted. `CoordinatorRecovery.tla` lets the coordinator crash once; your job is to bring it back, and to write the cfg that checks the result.

1. Run `./tla check 13-01-ex2`. The grader reports a deadlock: read its trace, and say what state the coordinator is in at the end. Your cfg stops earlier, with an error: a constant has no value.
2. Fill gap g1 in `CoordinatorRecovery.tla`. `Recover` restarts the coordinator. Before you write it, decide which variables were on disk, and so survive, and which were in memory, and so are lost. The comments on the variables say which is which.
3. Fill gap g1 in `CoordinatorRecovery.cfg`. Its checks are fixed below the gap; you write the model they run on. The module defines two behavior specs. Decide which one a liveness check needs, and why, then give the participants. Leave deadlock checking on.
4. Run the check until both cfgs pass.

`CoordinatorRecovery.grader.cfg` is the course's check of your `Recover`: it runs the same properties whatever your cfg says. Leave it as it is. Nothing checks the participants you give your own cfg: one participant passes too, and checks nothing, since `Consistent` needs two to disagree.

Then try the tempting wrong answer: let `Recover` start over with `coord` back at `"collecting"`. Predict what TLC will say before you run it.

Hints: `HINTS.md`, under "13-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/13-distributed-systems/exercises/01-ex2-bring-the-coordinator-back/`; open it after you have a passing answer of your own.

Both cfgs must meet their goal, "goal met: pass", with every action firing and `CommittedAfterCrash` reached. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 13-01-ex2` prints "goal met: pass".
