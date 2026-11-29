---
id: 90-01-ex1
tier: warm-up
minutes: 5
lesson: 90-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 90-01-ex1 · Bounded counter

A fixture exercise for the engine's own tests. As committed, `Inc` has no guard, so the counter climbs past `Max` and TLC reports a violation of `InBounds`. Fill gap g1 so that `Inc` fires only while the counter is below `Max`.

Done when: `./tla --root scripts/selftest check 90-01-ex1` prints "goal met: pass".
