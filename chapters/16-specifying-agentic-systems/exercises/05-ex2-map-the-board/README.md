---
id: 16-05-ex2
tier: core
minutes: 8
lesson: 16-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-05-ex2 · Map the board

**Tier:** core. **Time:** about 8 minutes.

One step past the lesson. The fenced board in `TaskBoard.tla` has one new action: a requester may `Cancel` a task that nobody has ever leased. Its users now see a `WorkQueue` (`WorkQueue.tla`), with three variables: tasks still to do, the pairs `<< task, worker >>` for finished tasks, and the tasks withdrawn unfinished. The mapping is blank, and so is most of the cfg.

1. Run `./tla check 16-05-ex2`. SANY stops: the instance of `WorkQueue` needs `QTodo`, `QFinished` and `QWithdrawn`, and they do not exist yet.
2. Before you write anything, try the lesson's mapping in your head: the queue's tasks to do are the tasks whose status is not `"done"`. Which board step would that mapping turn into a step `WorkQueue` cannot take?
3. Fill gap g1 in `TaskBoard.tla`: `QTodo`, `QFinished` and `QWithdrawn`, each in terms of the board's variables.
4. Fill gap g1 in `TaskBoard.cfg`: the spec, `Workers = {w1, w2}` and `Tasks = {t1, t2}` as model values, `MaxLeases = 2`, `TypeOK`, `OneWriter`, and the refinement.
5. The check also runs `TaskBoard.grader.cfg`, the course's check of your mapping. It checks `OneWriter` and the refinement whatever your cfg says, and its witness needs the mapped queue to settle with one task withdrawn and one finished. Leave that file as it is.

A refinement violation prints `property ?` instead of `property Refines`: TLC names the place in `WorkQueue.tla` that failed, not the operator. Read the trace; it is the same check.

Hints: `HINTS.md`, under "16-05-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/16-specifying-agentic-systems/exercises/05-ex2-map-the-board/`; open it after you have a passing answer of your own.

Both cfgs must meet their goals: "goal met: pass" for `TaskBoard.cfg` and for `TaskBoard.grader.cfg`.

Done when: `./tla check 16-05-ex2` prints "goal met: pass".
