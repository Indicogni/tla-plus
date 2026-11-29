---
id: 06-02-ex1
tier: warm-up
minutes: 5
lesson: 06-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-02-ex1 · Pick a free task

**Tier:** warm-up. **Time:** about 5 minutes.

`TaskBoard.tla` is the lesson's board, with the first step of the worker's loop missing: the line that scans the board and remembers a free task.

1. Run `./tla check 06-02-ex1`. TLC reports a deadlock in the initial state. Why can no worker take even one step?
2. Fill gap g1: `Pick(w)` chooses any task nobody owns, stores it in `mine[w]`, and moves the worker on to `"claim"`. The board itself is only read. `\E t \in Tasks : …` is read "there is some task t such that …", and TLC tries every such task.
3. Run the check. The goal is the lesson's counterexample: two workers who both believe they own the same task.

The check also runs `MCTaskBoard.cfg`, the course's own test of your `Pick`: one pick at a time, so nobody can claim a task behind someone's back. There, `ClaimsHold` must hold and the board must be cleared. Leave the two `MC` files as they are.

Hints: `HINTS.md`, under "06-02-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/06-concurrency-is-interleaving/exercises/02-ex1-pick-a-free-task/`; open it after you have an answer of your own.

Both cfgs must meet their goals: "goal met: violation ClaimsHold" for `TaskBoard.cfg`, and "goal met: pass" for `MCTaskBoard.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 06-02-ex1` prints "goal met: violation ClaimsHold".
