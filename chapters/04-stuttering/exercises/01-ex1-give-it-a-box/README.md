---
id: 04-01-ex1
tier: warm-up
minutes: 5
lesson: 04-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 04-01-ex1 · Give it a box

**Tier:** warm-up. **Time:** about 5 minutes.

A car ferry: cars board one at a time, the ferry crosses with at least one car aboard, and the cars aboard drive off together. `Ferry.tla` has the variables, `TypeOK`, `Init`, the three actions and `Next`. It has no behavior formula yet: `Spec` is only `Init`.

1. Run `./tla check 04-01-ex1` and read TLC's error. It blames "the configuration file". The cfg does say `SPECIFICATION Spec`. So where did TLC look for the next-state relation, and what did it find there?
2. Fill gap g1 in `Ferry.tla`: start in `Init`, then every step is a `Next` step or leaves every variable unchanged. The lesson's `HourClock.tla` has the same shape.
3. Run the check again. This time `./tla` also checks that `Board`, `Cross` and `Unload` each fire, so a box that leaves one out fails, and that the witness `FullSouth`, a full deck on the south bank, is reached. If a `TLC warning:` line appears, read the whole warning in the raw log that `./tla` names: a box with the wrong subscript still passes this check, and that warning is the only sign.

Hints: `HINTS.md`, under "04-01-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/04-stuttering/exercises/01-ex1-give-it-a-box/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 04-01-ex1` prints "goal met: pass".
