---
id: 03-05-ex1
tier: warm-up
minutes: 5
lesson: 03-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-05-ex1 · Type the thermostat

**Tier:** warm-up. **Time:** about 5 minutes.

A teammate's thermostat deadlocks. TLC prints a trace that ends with the room at the bottom of the band and nothing able to happen next. The teammate has stared at `Cool` and `SwitchOn`, the two actions that should fire there, and cannot see anything wrong with either.

1. Run `./tla check 03-05-ex1`. Read the last state of the trace with `./tla trace --full`: every variable, not only the ones that changed.
2. Fill gap g1 with a real `TypeOK`: `temp` is a natural number, and `heater` is one of the two strings `"on"` and `"off"`.
3. Run the check again and compare the two traces. Where does each one stop? Which action does the new trace end on, and what is wrong in it?
4. Why did the room keep cooling for a while after the bad value appeared, instead of getting stuck at once? Read the guard of `Cool`.

Your goal is the `TypeOK` violation, not the fix. The check accepts any `TypeOK` that the bad value breaks, even one with no `temp` conjunct, so compare yours with step 2 yourself. Write the fix in your notes; then try it in a copy if you like. <!-- lint-allow: number reason=a step number of this README's list, not a count -->

Hints: `HINTS.md`, under "03-05-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/03-meet-tlc/exercises/05-ex1-type-the-thermostat/`; open it after you have a passing answer of your own.

Done when: `./tla check 03-05-ex1` prints "goal met: violation TypeOK".
