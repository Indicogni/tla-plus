---
id: 11-04-ex1
tier: warm-up
minutes: 5
lesson: 11-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-04-ex1 · Tick on writes

**Tier:** warm-up. **Time:** about 5 minutes.

`LockstepKV.tla` is the lesson's step-locked clock: it swings on every step of the protocol, and `CKStep` fails on the first one. Keep the clock and keep the mapping `beat <- clock`. Change only when the clock swings.

1. Run `./tla check 11-04-ex1` and read the two-state trace. Which part of the shadow moved, and which did not?
2. Fill gap g1 in `LockstepKV.tla`: the clock swings on a step that changes the primary's map, and stays where it is on every other step. `primary'` is the primary's map after the step.
3. Run the check until it passes with the shadow witness `ShadowFull` reached.

Ask yourself afterwards: a put can write the value a key already holds, and then the primary's map does not change. If the clock swung on every `PrimaryApply` instead, would the check still pass? Predict from `ClockedKV`'s `Write`, whose first conjunct asks for a new value, then try it.

Hints: `HINTS.md`, under "11-04-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/11-refinement/exercises/04-ex1-tick-on-writes/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 11-04-ex1` prints "goal met: pass".
