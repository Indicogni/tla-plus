---
id: 11-03-ex3
tier: stretch
minutes: 40
lesson: 11-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-03-ex3 · The board is a queue

**Tier:** stretch. **Time:** about 40 minutes. Off the core clock: this is on the mastery path.

The TaskBoard from chapters 06, 08 and 10 is back, in `TaskBoard.tla`. Each task has a status, `log` records the posting order, and each worker's `holder` entry names the task it holds. The team says "it's a work queue". Nothing on the board is a queue. Write the queue's intent, the mapping and the cfg, and find out.

1. Run `./tla check 11-03-ex3`. Two cfgs run. Your `MCTaskBoard.cfg` names a spec and nothing else, so TLC stops: no value for `Tasks`. The course's `MCTaskBoard.grader.cfg` stops too: your `Queue`'s `Init` is still `FALSE`.
2. In `Queue.tla`, fill gaps g1 to g5: `TypeOK`, `Init`, and the three actions. A task joins the back if it is neither waiting nor held; a free worker takes the front; a worker finishes the task it holds. Two variables: `q` and `holding`.
3. In `MCTaskBoard.tla`, fill gap g1: map `q` to the tasks that are waiting, in the order they were posted, and `holding` to what each worker holds. Look up `SelectSeq` in the standard module `Sequences`.
4. In `MCTaskBoard.cfg`, fill gap g1: the board's spec, three tasks, two workers, the board's own invariants, and both halves of `Q!Spec` as properties. Leave the header lines as they are.
5. Run the check until both cfgs pass. The grader checks both halves of `Q!Spec` with three witnesses: `AllDone` on the board, and two on the shadow, `ShadowTwoWaiting` and `ShadowTwoHeld`, so a mapping that never moves cannot pass. Leave `MCTaskBoard.grader.cfg` and the witness definitions as they are. The grader checks one direction only, that the board refines your `Queue`, so an intent looser than a queue passes it too. Check the strict side yourself: does `Dequeue` take only the front, and does `Enqueue` refuse a task that is waiting or held? Your own cfg passes without its `PROPERTY` lines; the grader checks those properties for you.
6. Break your mapping once on purpose: order `q` by something other than the posting order. Which action of the board does TLC catch?

Leave `TaskBoard.tla` as it is: the exercise is to describe it, not to change it.

Hints: `HINTS.md`, under "11-03-ex3 hint 1" to "hint 3". The solution is in `solutions/chapters/11-refinement/exercises/03-ex3-board-as-queue/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Both cfgs must meet their goal, "goal met: pass".

Done when: `./tla check 11-03-ex3` prints "goal met: pass".
