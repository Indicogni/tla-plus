---
id: 04-04-ex2
tier: core
minutes: 8
lesson: 04-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 04-04-ex2 · A second hand

**Tier:** core. **Time:** about 8 minutes.

Add a second hand to the minute clock. `SecondClock.tla` has the three variables, the course's checks, and a finished `TickMinute` to read first. You write `TickSecond`, and you update `TickHour`, which still behaves as if seconds did not exist.

The cfg checks five action properties the course wrote: each hand on its own still steps like a clock hand (`HourSteps`, `MinuteSteps`, `SecondSteps`), the minute hand moves only as the second hand passes 59 (`MinuteOnTheMinute`), and when it passes 59 the minute hand does move (`SecondsCarry`).

1. Run `./tla check 04-04-ex2`. Why can nothing happen in the very first state?
2. Fill gap g1: the second hand moves on one second, and the other two hands stay where they are. Run the check. TLC now stops with an error in `TickHour`. Read which variable it names.
3. Fill gap g2: at the end of an hour, all three hands move. Use `TickMinute` as your model.
4. Run the check until it passes. A clock with a second hand has a lot of states, so give it a few seconds. If an action property fails, the trace can run to thousands of lines of `TickSecond`: the evidence is the last two states, the bad step.

Before you open the solution, say in one sentence why adding a whole new hand did not break the hour clock's property: what does a `TickSecond` step look like to `HourSteps`?

Hints: `HINTS.md`, under "04-04-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/04-stuttering/exercises/04-ex2-a-second-hand/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 04-04-ex2` prints "goal met: pass".
