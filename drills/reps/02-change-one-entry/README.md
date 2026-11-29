---
id: rep-02
tier: rep
minutes: 10
revisit: 05-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-02 · Change one entry

**Tier:** idiom rep. **Time:** about 10 minutes. AI is allowed for reps, as for Warm-up and Core practice; it will not make you faster at the thing a rep trains, and a rep it makes green by editing a cfg is not done.

Two functions describe the cloakroom: `hook` maps hooks to coats, `stub` maps coats to hook numbers. Checking a coat in changes one entry of each. `CheckOut`, below the gap, is a worked example.

1. Run `./tla check drills/reps/02-change-one-entry`. TLC reports a deadlock in the very first state. Why can nothing happen at all?
2. Fill gap g1 in `CoatCheck.tla`: coat `c`, still with its owner, goes on free hook `h`, and its stub records `h`.
3. Run the check. `StubsMatch` must hold, both actions must fire, and the witness `RailFull` must be reached.

A tempting first try is `hook'[h] = c`. Try it once: TLC cannot evaluate it, because `hook'` has no value yet that could be applied to `h`. A primed function is defined whole, and `EXCEPT` is how you write "the same function, except at one point".

Hints: `drills/HINTS.md`, under "rep-02 hint 1" to "hint 3". The solution is in `solutions/drills/reps/02-change-one-entry/`; open it after you have an answer of your own. If this felt slow, revisit lesson 05-02.

Done when: `./tla check drills/reps/02-change-one-entry` prints "goal met: pass".
