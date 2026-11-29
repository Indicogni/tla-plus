<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Here is `HeatPump.tla` with its cfg. The requirement is `InBand`: the reading never leaves the range from `Low` to `High`.

What I checked, with `Low = 18` and `High = 21`:

- TLC found no violation of `TypeOK` or `InBand`.
- Every action fires at least once.
- The witnesses `Heating` and `AtHighWhileHeating` are both reached, so the pump does run and does warm the room to the top of the band.

What I did not check: other values of `Low` and `High`, anything about time or how fast the room drifts, and whether the pump ever starts at all (that is a liveness question; this spec has no fairness, so it would not hold).
