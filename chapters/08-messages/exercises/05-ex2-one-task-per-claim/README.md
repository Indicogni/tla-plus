---
id: 08-05-ex2
tier: core
minutes: 8
lesson: 08-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-05-ex2 · One task per claim

**Tier:** core. **Time:** about 8 minutes.

The TaskBoard over a network. A worker's claim can arrive at the board twice, and the board answers every claim with a free task. One worker ends up assigned two tasks and works on one of them.

1. Run `./tla check 08-05-ex2` and read the trace. Which requirement fails, `OneHolder` or `NoOrphan`, and what does the board believe at the end?
2. Change gap g1 so that a claim arriving a second time changes nothing at the board. What does the board already know about `w` that it could check? A repeated claim needs no answer of its own: the grant is already in the network.
3. Run the check until it passes with the witness `AllBusy`.

A different fix takes the claim out of `claims` when the board assigns a task. Try it. It is a claim about the network, not about the board: why does TLC still find the bug?

Hints: `HINTS.md`, under "08-05-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/08-messages/exercises/05-ex2-one-task-per-claim/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 08-05-ex2` prints "goal met: pass".
