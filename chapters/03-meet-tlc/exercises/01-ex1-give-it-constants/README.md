---
id: 03-01-ex1
tier: warm-up
minutes: 5
lesson: 03-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-01-ex1 · Give it constants

**Tier:** warm-up. **Time:** about 5 minutes.

`KitchenMeasures.tla` is the spec from the lesson, unchanged. Its cfg has lost the line that gives the constants their values, so TLC does not know how big the jugs are.

1. Run `./tla check 03-01-ex1` and read the error. Which program reported it: SANY or TLC? How can you tell?
2. Fill gap g1 in `KitchenMeasures.cfg`: a 3-cup small jug and a 7-cup big jug. Delete the `\* GAP` line.
3. Run the check again. Look at the two lines `./tla` adds after the verdict. Some other jug sizes would pass too, so check the constants named on the first line.

The module declares `Small` and `Big` and never says how big they are. That is on purpose: the same module describes every pair of jugs, and the cfg chooses one.

Hints: `HINTS.md`, under "03-01-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/03-meet-tlc/exercises/01-ex1-give-it-constants/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 03-01-ex1` prints "goal met: pass".
