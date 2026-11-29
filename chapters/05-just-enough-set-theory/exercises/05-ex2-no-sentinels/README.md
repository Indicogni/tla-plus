---
id: 05-05-ex2
tier: core
minutes: 8
lesson: 05-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-05-ex2 · No sentinels

**Tier:** core. **Time:** about 8 minutes.

A teammate's storeroom. When a bin runs out, `Ship` writes the string "empty" into it, "for the restock report". The cfg names `TypeOK`, but the teammate's `TypeOK` checks only that every bin has an entry.

1. Run `./tla check 05-05-ex2`. TLC stops with an error inside `Receive`: "The first argument of < should be an integer". `Receive` did nothing wrong. Find the step that put the string there.
2. Change `TypeOK` (gap g1) so that it says what kind of value a bin holds: a whole number of units, from 0 to `Cap`.
3. Change `Ship` (gap g2) so that only numbers go into `qty`. The report, `EmptyBins`, already derives the empty bins from the numbers.
4. Run the check until it passes with both witnesses. Delete both `\* GAP` markers when you are done.

The check also runs four course cfgs. Three test your `TypeOK`: `MCStoreroom.cfg` runs the teammate's `Ship`; its goal is an error inside `TypeOK`, not a violation, and hint 3 says why. `MCStoreroom.overfull.cfg` and `MCStoreroom.underflow.cfg` each run a storeroom with one off-by-one guard, so a bin reaches `Cap + 1` or -1, and your `TypeOK` must be violated in both. `MCStoreroom.step.cfg` checks that every step of your `Spec` moves one bin by one unit. Leave the `MC` files as they are.

Hints: `HINTS.md`, under "05-05-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/05-just-enough-set-theory/exercises/05-ex2-no-sentinels/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

All five cfgs must meet their goals, each in its own block of output: "goal met: pass" for `Storeroom.cfg` and `MCStoreroom.step.cfg`, "goal met: error Evaluating invariant TypeOK failed" for `MCStoreroom.cfg`, and "goal met: violation TypeOK" for the other two. Read each block's goal line, not only the last line.

Done when: `./tla check 05-05-ex2` prints "goal met: pass".
