---
id: 09-05-ex3
tier: stretch
minutes: 40
lesson: 09-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-05-ex3 · Launch countdown

**Tier:** stretch. **Time:** about 40 minutes.

A blank page, almost. `Launch.tla` names the variables, the actions and two witnesses; every body is a placeholder, and so are both cfgs. You write the rest.

The countdown:

- The clock starts at `Start` and counts down by one while it is running and above zero.
- The launch director may hold a running count above zero, but no more than `MaxHolds` times. A held count can resume.
- At zero, the rocket ignites, once. After that nothing else happens.
- Safety, `NoEarlyLaunch`: the rocket never ignites before the count reaches zero.
- Liveness, `EventuallyLaunched`: the rocket ignites, sooner or later.

Steps:

1. Run `./tla check 09-05-ex3`. What does TLC say about an `Init` that is `FALSE`?
2. Fill gaps g1 to g10 in `Launch.tla`. `Spec` carries the assumption your liveness property needs; `Finished` says where the system may rest.
3. Fill gap g1 in `Launch.cfg` (the safety cfg, deadlock checking on) and in `Launch.live.cfg` (the liveness cfg), with `Start = 3` and `MaxHolds = 2`.
4. Run the check until it passes with full coverage and both witnesses. The course adds six checks in `MCLaunch.tla`. `MCLaunch.safety.cfg` and `MCLaunch.live.cfg` run your two properties on your own `Spec`, whatever your cfgs name; the safety one also checks that a held count is above zero, that no more than `MaxHolds` holds are called, and that the clock does not move while the count is held. Those two are what grade your properties: your own cfgs would pass even if they named no check at all. `MCLaunch.endless.cfg` runs your countdown with unlimited holds, `MCLaunch.scrub.cfg` one that reaches zero and rests on the pad without igniting, and `MCLaunch.early.cfg` one with ignition at any count; your properties must fail there. `MCLaunch.noignite.cfg` has no igniter and no rest, so the count reaches zero and stops; your `Finished` must leave that a deadlock.
5. Read the `MCLaunch.endless.cfg` trace. Why does it loop rather than stop, and which conjunct of your own `Hold` rules that loop out of `Spec`?

All eight cfgs must meet their goals: "goal met: pass" for `Launch.cfg`, `Launch.live.cfg`, `MCLaunch.safety.cfg` and `MCLaunch.live.cfg`, "goal met: property EventuallyLaunched" for `MCLaunch.endless.cfg` and `MCLaunch.scrub.cfg`, "goal met: violation NoEarlyLaunch" for `MCLaunch.early.cfg`, and "goal met: deadlock" for `MCLaunch.noignite.cfg`. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Hints: `HINTS.md`, under "09-05-ex3 hint 1" to "hint 3". The solution is in `solutions/chapters/09-eventually/exercises/05-ex3-launch-countdown/`; open it after you have a passing answer of your own.

Done when: `./tla check 09-05-ex3` prints "goal met: pass".
