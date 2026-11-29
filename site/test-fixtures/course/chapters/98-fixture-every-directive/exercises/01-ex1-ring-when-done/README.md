---
id: 98-01-ex1
tier: warm-up
minutes: 10
lesson: 98-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Ring only when the time is up

`TeaTimer.tla` has one gap: the guard on `Ring`. As written, the timer can ring with minutes still on the dial. Replace the placeholder so that Ring fires only when no time is left, then delete the `\* GAP` marker.

The cfg checks `TypeOK`, the witness `CanRun`, and that every action fires at least once.

Done when: `./tla check 98-01-ex1` prints "goal met: pass".
