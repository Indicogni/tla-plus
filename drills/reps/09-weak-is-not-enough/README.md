---
id: rep-09
tier: rep
minutes: 10
revisit: 10-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-09 · Weak is not enough

**Tier:** idiom rep. **Time:** about 10 minutes. AI is allowed for reps, as for Warm-up and Core practice; it will not make you faster at the thing a rep trains, and a rep it makes green by editing a cfg is not done.

The robot can dock only while the beacon is lit, and the beacon blinks for ever. `Spec` asks for weak fairness on `Dock`.

1. Run `./tla check drills/reps/09-weak-is-not-enough`. TLC reports that `EventuallyDocked` is violated and prints a lasso: a trace that ends in a loop. Before you read the loop, predict what happens in it.
2. `WF_vars(Dock)` says: if `Dock` is enabled *continuously* from some point on, a `Dock` step eventually happens. Is `Dock` ever continuously enabled in that loop?
3. Fill gap g1 in `RobotDock.tla`: the fairness the dock needs. Change only the line in the gap, and keep it a fairness condition, `WF_` or `SF_` of an action. Writing the conclusion itself, `<>(robot = "docked")`, into `Spec` passes the check and argues nothing; `./tla` cannot tell, so that rule is yours to keep.
4. Run the check. `EventuallyDocked` must hold, every action must fire, and `Docked` must be reached.

`WF_vars(Next)` and `SF_vars(Next)` are worth one try each. Both fail. A fairness condition about the whole of `Next` is satisfied by the blinking alone.

Hints: `drills/HINTS.md`, under "rep-09 hint 1" to "hint 3". The solution is in `solutions/drills/reps/09-weak-is-not-enough/`; open it after you have an answer of your own. If this felt slow, revisit lesson 10-03.

Done when: `./tla check drills/reps/09-weak-is-not-enough` prints "goal met: pass".
