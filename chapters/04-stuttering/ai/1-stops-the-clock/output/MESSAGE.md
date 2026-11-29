<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is `WallClock.tla` with its cfg. It models the 24-hour wall clock you described: minutes tick one at a time, and at minute 59 the next tick rolls the minutes over and advances the hours, wrapping after 23.

You asked for a check that the hours display "behaves like an hour clock". That is `HoursOnlyTick`:

```
HoursOnlyTick == [][HourTick]_<< hours, minutes >>
```

It holds for every behavior of `Spec`. The reasoning is short. There are two kinds of step. An `HourRollover` step advances the hours by one, which is exactly `HourTick`. A `MinuteTick` step does not touch the hours at all, so as far as the hours display is concerned nothing happens: it is a stuttering step, a moment in which the clock is stopped. The `[A]_v` form always permits stuttering steps, which is the whole point of TLA+'s stuttering invariance. So every step either satisfies `HourTick` or stutters, and the property holds.

I put `<< hours, minutes >>` in the subscript to cover the clock's whole state, so that no change can slip past the property unnoticed.

The cfg checks `TypeOK` and `HoursOnlyTick`. Let me know if you'd like an alarm added.
