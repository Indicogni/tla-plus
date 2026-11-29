---
id: 03-04-ex1
tier: warm-up
minutes: 5
lesson: 03-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-04-ex1 · Other jugs

**Tier:** warm-up. **Time:** about 5 minutes.

Same spec, different kitchen: a 4-cup small jug and a 6-cup big jug.

Before you change anything, write three predictions in `NOTES.md`:

- Is 5 cups still possible?
- How many distinct states will TLC report?
- What depth will it report?

Then:

1. Fill gap g1 in `KitchenMeasures.cfg` with the new sizes.
2. Run `./tla check 03-04-ex1` and compare TLC's numbers with yours. Some other sizes would pass too, so check the constants named on the first line.
3. In 03-03-ex2, a passing `NeverFive` was a bug report. Why is a passing `NeverFive` fine here? Name the evidence in the output that does not depend on `NeverFive` and shows that the model is not stuck.

Hints: `HINTS.md`, under "03-04-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/03-meet-tlc/exercises/04-ex1-other-jugs/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 03-04-ex1` prints "goal met: pass".
