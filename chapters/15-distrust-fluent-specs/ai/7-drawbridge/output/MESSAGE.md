<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is the drawbridge controller in `Drawbridge.tla`, with `Drawbridge.cfg`.

Cars drive on only while the bridge is down and leave in their own time. The bridge is raised only when no car is on it, and lowered after a boat has passed. Individual cars are abstracted to a count, and the time raising takes is left out.

TLC results with `MaxCars = 2`:

- No violation of `TypeOK` or `NoCarOnRaisedBridge`.
- All five actions fire.
- Both witnesses are reached: `FullBridge` (two cars on the bridge) and `BoatUnder` (a boat has passed under the raised bridge).

Not checked: that a waiting boat eventually gets through, or that cars eventually get across. There is no fairness in the spec, so both would fail as liveness properties, and the requirement only asked for the safety rule.
