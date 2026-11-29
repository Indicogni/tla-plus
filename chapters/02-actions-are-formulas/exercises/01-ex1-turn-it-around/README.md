---
id: 02-01-ex1
tier: warm-up
minutes: 5
lesson: 02-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 02-01-ex1 · Turn it around

**Tier:** warm-up. **Time:** about 5 minutes.

`EggTimer.tla` is a kitchen timer. Its `Countdown` action says, correctly, that the new value of `left` is one less than the old value. It says it as `left - 1 = left'`, the mirror image of the way `HourClock` writes `Tick`.

1. Predict before you run: will TLC accept the action, report a violation, or stop with an error? Write your answer down.
2. Run `./tla check 02-01-ex1`. The summary says "TLC error: TLC threw an unexpected exception." That is TLC's wrapper for an error it hit while evaluating, not a crash (lesson 02-01, reveal b). In your terminal, open the file named on the `raw log:` line and find the sentence that names an identifier. Which identifier, and why does TLC call it undefined when the module plainly declares it?
3. Fill gap g1: write the same equation with `left'` on the left of `=`. Delete the `\* GAP` marker.
4. Run the check again.

The cfg also checks `OneMinuteAtATime`, a claim the course wrote about steps: the timer only counts down by one minute or winds back to 3. You only read its verdict.

You changed the order of one equation and nothing else. Logically the action is the same. Only TLC's way of computing it changed.

Hints: `HINTS.md`, under "02-01-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/02-actions-are-formulas/exercises/01-ex1-turn-it-around/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 02-01-ex1` prints "goal met: pass".
