---
id: 04-01-ex2
tier: core
minutes: 8
lesson: 04-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 04-01-ex2 · Ring, then rest

**Tier:** core. **Time:** about 8 minutes.

A wind-up egg timer counts down from `Start` and rings once at zero. Then it has nothing left to do, and TLC reports a deadlock: a reachable state with no `Next` step. Here the stop is the design, not a bug. Chapter 03 said that when stopping is intended, the spec should say so. You will say it with one action.

1. Run `./tla check 04-01-ex2` and read the deadlock trace to its last state. Is anything wrong with the timer in that state?
2. Fill gap g1 in `EggTimer.tla`: `Done` is a step that changes nothing, and it is possible only after the bell has rung. Keep the `UNCHANGED vars` line.
3. Run the check again. The run also checks three cfgs the course wrote. Two are a broken timer plus your `Done`: `MCEggTimer.cfg`, whose dial jams one tick before zero, and `MCEggTimer.silent.cfg`, whose dial reaches zero while the bell is broken. Neither timer rings, so each stop is a real bug, and TLC must still report the deadlock there. A `Done` that lets the timer stutter before the bell has rung would hide it. A third, `MCEggTimer.bell.cfg`, runs your own timer and checks in every state that `Done` is possible only once the bell has rung. Leave the `MCEggTimer` files as they are.
4. Before you look at the solution, write one sentence: which behaviors does `Spec` allow with `Done` that it did not allow without it? (The lesson's `Rest` is the clue.)

Deadlock checking stays on in every cfg. Turning it off would also hide the jammed dial.

Hints: `HINTS.md`, under "04-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/04-stuttering/exercises/01-ex2-ring-and-rest/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

All four cfgs must meet their goals: "goal met: pass" for `EggTimer.cfg` and `MCEggTimer.bell.cfg`, and "goal met: deadlock" for `MCEggTimer.cfg` and `MCEggTimer.silent.cfg`.

Done when: `./tla check 04-01-ex2` prints "goal met: pass".
