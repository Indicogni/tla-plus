---
id: 16-05-ex1
tier: warm-up
minutes: 5
lesson: 16-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 16-05-ex1 · Fence the write

**Tier:** warm-up. **Time:** about 5 minutes.

The lesson's task board, with the store's check left open. The starter's store accepts every write, and a later write replaces the earlier output. Two invariants check it: `OneWriter` (the store accepts one write per task) and `KeptIsLatest` (the write it kept carries the task's latest token). Do this one before you open 16-05-ex2, whose board is already fenced.

1. Run `./tla check 16-05-ex1` and read the trace. Which write did the store keep for the task, and how many leases had the task had by then?
2. Fill gap g1 in `TaskBoard.tla`: when the store keeps a write for task `t` that carries token `k`.
3. Run the check again. It must pass, with every action firing and every witness reached, including a task finished by its newer lease while the old holder still thinks it holds one, and a task finished on a lease that was never replaced.

Hints: `HINTS.md`, under "16-05-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/16-specifying-agentic-systems/exercises/05-ex1-fence-the-write/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 16-05-ex1` prints "goal met: pass".
