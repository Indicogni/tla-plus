---
id: rep-01
tier: rep
minutes: 10
revisit: 02-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-01 · Frame an action

**Tier:** idiom rep. **Time:** about 10 minutes.

The sprinkler's `MoveOn` says what happens to `zone`, and nothing about `valve` or `watered`. In TLA+, saying nothing is not the same as saying "unchanged".

1. Run `./tla check drills/reps/01-frame-the-step`. TLC stops with an error on the first `MoveOn` step. Read it: which variables does it name, and in which action?
2. Fill gap g1 in `Sprinkler.tla`: say that moving on leaves the other two variables as they were.
3. Run the check again. `WetIsRecorded` and `RecordedOnlyWhenOpened` must hold, every action must fire, and `AllWatered` must be reached. The second property catches a frame that says something about `watered` other than "unchanged".

Try `UNCHANGED vars` once, on purpose, before the right answer. TLC accepts the spec, prints a warning, and `./tla` reports that `MoveOn` never fired. Ask why a step that changes `zone` and keeps `zone` unchanged can never happen.

Hints: `drills/HINTS.md`, under "rep-01 hint 1" to "hint 3". The solution is in `solutions/drills/reps/01-frame-the-step/`; open it after you have an answer of your own. If this felt slow, revisit lesson 02-02.

Done when: `./tla check drills/reps/01-frame-the-step` prints "goal met: pass".
