---
id: rep-07
tier: rep
minutes: 10
revisit: 08-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-07 · Messages as records

**Tier:** idiom rep. **Time:** about 10 minutes. AI is allowed for reps, as for Warm-up and Core practice; it will not make you faster at the thing a rep trains, and a rep it makes green by editing a cfg is not done.

The air is a set of records. Sending adds a record; hearing tests that a record is in the set. Nothing is ever removed, so a message once sent can be heard again.

1. Run `./tla check drills/reps/07-messages-as-records`. TLC finds no violation, and `./tla` reports `coverage-gap Answer`: the action never fired. `Hear` cannot fire either. Why not?
2. Fill gap g1 in `RadioCheck.tla`: station `s`, having heard a call addressed to it, sends `[type |-> "clear", from |-> s]`.
3. Run the check. `TypeOK` and `SpeakWhenCalled` must hold, every action must fire, and `AllTicked` must be reached.

Two slips are worth making once. A reply with the field `to` instead of `from` is a record of the wrong shape, and `TypeOK` says so. A reply that does not wait for its call breaks radio discipline, and `SpeakWhenCalled` says so.

Hints: `drills/HINTS.md`, under "rep-07 hint 1" to "hint 3". The solution is in `solutions/drills/reps/07-messages-as-records/`; open it after you have an answer of your own. If this felt slow, revisit lesson 08-01.

Done when: `./tla check drills/reps/07-messages-as-records` prints "goal met: pass".
