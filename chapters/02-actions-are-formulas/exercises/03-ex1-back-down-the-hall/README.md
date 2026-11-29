---
id: 02-03-ex1
tier: warm-up
minutes: 5
lesson: 02-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 02-03-ex1 · Back down the hall

**Tier:** warm-up. **Time:** about 5 minutes.

A robot vacuum rolls along a hallway of four tiles. Its one action, `Roll`, is a disjunction, but so far only one disjunct says anything: the robot may roll forward. The other is `FALSE`, which no step satisfies.

1. Predict: what does TLC report, and in which state?
2. Run `./tla check 02-03-ex1` and read the first block, `Hallway.cfg`. Compare it with your prediction. The second block, `Hallway.rollback.cfg`, is the course's check that the robot may roll back one tile from every tile except 0; it fails on tile 1, which tells you the same story from another side.
3. Fill gap g1 with a second disjunct: when the robot is not on tile 0, it may roll back one tile. Give the disjunct its own guard, the way the first one has. Delete the `\* GAP` marker.
4. Run the check again. Then try your disjunct without its guard. Which claim fails, and on which tile?

`Hallway.cfg` also checks `OneTileAtATime`, a claim the course wrote about steps: every step moves the robot by one tile. Chapter 04 explains how such claims work; here you only read its verdict.

Hints: `HINTS.md`, under "02-03-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/02-actions-are-formulas/exercises/03-ex1-back-down-the-hall/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

You are done only when both blocks print the line below and neither prints "goal not met". The starter already ends "2 of 2 checks met their expected outcome", because both starter outcomes are the expected ones, so read the "goal met" lines, not the count.

Done when: `./tla check 02-03-ex1` prints "goal met: pass".
