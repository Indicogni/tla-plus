---
id: 04-04-ex1
tier: warm-up
minutes: 5
lesson: 04-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 04-04-ex1 · AM and PM

**Tier:** warm-up. **Time:** about 5 minutes.

An hour clock with a small window that shows "am" or "pm". It starts at midnight: `12`, "am". The window should change when the hand goes from `11` to `12`, and at no other time. The cfg checks three action properties the course wrote: `HourSteps` (the hand alone is a valid hour clock), `HalfRule` (the window changes only when the hand goes from `11` to `12`) and `HalfFlips` (and then it does change, at noon and at midnight).

1. Run `./tla check 04-04-ex1` and read the trace. Which property failed, and on which step?
2. Fill gap g1 in `AmPmClock.tla`: write the new value of `half`. Leave the line for `hr'` as it is.
3. Run the check again. The witness `ElevenPm` needs a whole day: if it is not reached, the window never changes.

Whatever you do to `half`, `HourSteps` cannot see it. The window is outside the hour clock's subscript.

Hints: `HINTS.md`, under "04-04-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/04-stuttering/exercises/04-ex1-am-and-pm/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 04-04-ex1` prints "goal met: pass".
