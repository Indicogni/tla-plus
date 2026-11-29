---
id: 13-02-ex2
tier: core
minutes: 8
lesson: 13-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-02-ex2 · Four acceptors

**Tier:** core. **Time:** about 8 minutes.

A teammate is moving the agreement service from three acceptors to four. Their change to `SingleDecree.tla` is one line: a quorum is now "at least half the acceptors", so that the cluster "survives losing half". Their cfg still checks three acceptors, and it passes.

1. Run `./tla check 13-02-ex2`. The teammate's cfg, `SingleDecree.teammate.cfg`, passes. `SingleDecree.cfg` and `SingleDecree.grader.cfg` check the cluster the change is for, four acceptors, and report a violation of `Agreement`. Before you read the trace, predict which two groups of acceptors it uses.
2. Fill gap g1 in `SingleDecree.tla`: quorums that keep `Agreement` with four acceptors.
3. Run again. With `Agreement` fixed, `SingleDecree.cfg` stops somewhere else. Fill its gap g1: the deadlock decision for this model, with a comment that gives a reason about the system and says what the setting would also hide.
4. Run the check until all three cfgs pass with `ChosenTwice` reached.

`SingleDecree.grader.cfg` is the course's check of your `Quorums`, with four acceptors whatever your cfg says. Leave it and `SingleDecree.teammate.cfg` as they are. Then answer in `NOTES.md`, under 13-02: with your quorums, how many of the four acceptors can go silent while a quorum still exists? Is that more than three acceptors gave you?

Hints: `HINTS.md`, under "13-02-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/13-distributed-systems/exercises/02-ex2-four-acceptors/`; open it after you have a passing answer of your own.

All three cfgs must meet their goal, "goal met: pass". If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 13-02-ex2` prints "goal met: pass".
