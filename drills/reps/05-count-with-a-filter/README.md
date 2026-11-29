---
id: rep-05
tier: rep
minutes: 10
revisit: 05-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-05 · Count with a filter

**Tier:** idiom rep. **Time:** about 10 minutes. AI is allowed for reps, as for Warm-up and Core practice; it will not make you faster at the thing a rep trains, and a rep it makes green by editing a cfg is not done.

A guest enters the sauna only if fewer than `Seats` guests are inside. The guard is written; the set it counts is not.

1. Run `./tla check drills/reps/05-count-with-a-filter`. TLC finds a violation of `NotOvercrowded`. Read the trace: how many guests end up inside, and why did the guard let the last one in?
2. Fill gap g1 in `Sauna.tla`: `Inside` is the set of guests whose `where` is `"sauna"`. Write it as `{x \in S : P(x)}`, read "the x in S such that P".
3. Run the check. `NotOvercrowded` must hold, both actions must fire, and the witness `BenchFull` must be reached.

`NotOvercrowded` and `BenchFull` do not use `Inside`, on purpose. If the guard and the invariant shared one helper, a wrong helper would make them wrong together, and TLC would agree with both. Try the map form `{where[g] : g \in Guests}` once and watch what the witness says.

Hints: `drills/HINTS.md`, under "rep-05 hint 1" to "hint 3". The solution is in `solutions/drills/reps/05-count-with-a-filter/`; open it after you have an answer of your own. If this felt slow, revisit lesson 05-01.

Done when: `./tla check drills/reps/05-count-with-a-filter` prints "goal met: pass".
