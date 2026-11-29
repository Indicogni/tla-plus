---
id: rep-08
tier: rep
minutes: 10
revisit: 09-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-08 · Leads to

**Tier:** idiom rep. **Time:** about 10 minutes.

"Every ring is answered" is not about one state. It is about what comes later. `~>` is read "leads to": `P ~> Q` says that whenever `P` holds, `Q` holds then or at some later point.

1. Run `./tla check drills/reps/08-leads-to`. Both cfgs pass. `RingAnswered` is `TRUE`, so nothing about the bell has been checked.
2. Fill gap g1 in `Doorbell.tla`: whenever the bell rings, the door is open then or later.
3. Run the check. `Doorbell.cfg` checks `Spec`, which has no fairness, so your property must fail: TLC will show a lasso in which the bell rings and then nothing happens for ever (stuttering), which `Spec` allows. `Doorbell.fair.cfg`, the course's check, uses `FairSpec`; there your property must pass. Leave that file as it is.

`<>(door = "open")` looks right and is not. Try it once and read which cfg rejects it, and why a quiet day with no visitors matters. `ringing ~> ~ringing` passes both cfgs, but only because in this module nothing except `Answer` stops the bell. It promises silence, not an open door, so it is the wrong claim even here.

Hints: `drills/HINTS.md`, under "rep-08 hint 1" to "hint 3". The solution is in `solutions/drills/reps/08-leads-to/`; open it after you have an answer of your own. If this felt slow, revisit lesson 09-04.

Done when: `./tla check drills/reps/08-leads-to` prints "goal met: property RingAnswered" for `Doorbell.cfg` and "goal met: pass" for `Doorbell.fair.cfg`.
