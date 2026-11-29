---
id: 05-02-ex1
tier: warm-up
minutes: 5
lesson: 05-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-02-ex1 · EXCEPT, not assignment

**Tier:** warm-up. **Time:** about 5 minutes.

The seating chart from the lesson, with `Book`'s update written the way you would assign to an array: `seat'[s] = g`.

1. Run `./tla check 05-02-ex1`. TLC stops with "model check: TLC error: TLC threw an unexpected exception." That line says only that something went wrong. Open the file named on the `raw log:` line in your terminal and find the cause: "In evaluation, the identifier seat is either undefined or not an operator." The first line under the summary points at `seat'[s]`. What had TLC not worked out yet when it got there?
2. Fill gap g1: the new chart is the old chart with seat `s` now holding `g`. Write it with `EXCEPT`.
3. Run the check. It should pass with both actions firing and `HouseFull` reached.

`Cancel`, a few lines below, already updates the chart the right way.

Hints: `HINTS.md`, under "05-02-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/05-just-enough-set-theory/exercises/02-ex1-except-not-assignment/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 05-02-ex1` prints "goal met: pass".
