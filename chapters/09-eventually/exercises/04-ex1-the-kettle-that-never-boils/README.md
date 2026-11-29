---
id: 09-04-ex1
tier: warm-up
minutes: 5
lesson: 09-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-04-ex1 · The kettle that never boils

**Tier:** warm-up. **Time:** about 5 minutes.

An electric kettle. Switch it on and it heats one step at a time until it boils, then clicks off and cools. The liveness property says that once it is switched on, it boils. TLC refutes it.

1. Run `./tla check 09-04-ex1`. Read the trace and the `TLC warning:` line under the verdict. How does the trace end? In its last state, which actions are enabled?
2. Read `Spec` in gap g1. Compare it with `FairSpec` in lesson 09-04.
3. Give `Spec` the assumption it is missing. Write it as fairness, as `FairSpec` does, not as the property itself: a `Spec` that assumes `OnLeadsToBoil` passes any check of `OnLeadsToBoil` and tells you nothing.
4. Run the check again. `Kettle.live.cfg` should pass, with every action firing and the witness reached. `Kettle.cfg`, the safety cfg, passes before and after: fairness never changes which states are reachable.

TLC's warning gave you the answer this time. It does not always appear: lesson 09-04's run of the buffer has no such warning. Learn to read the stutter, not the warning.

Hints: `HINTS.md`, under "09-04-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/09-eventually/exercises/04-ex1-the-kettle-that-never-boils/`; open it after you have a passing answer of your own.

Done when: `./tla check 09-04-ex1` prints "goal met: pass".
