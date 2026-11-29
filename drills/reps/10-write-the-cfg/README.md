---
id: rep-10
tier: rep
minutes: 10
revisit: 05-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-10 · Write the cfg

**Tier:** idiom rep. **Time:** about 10 minutes. AI is allowed for reps, as for Warm-up and Core practice; it will not make you faster at the thing a rep trains, and a rep it makes green by editing a cfg is not done.

The spec is finished. The cfg is not: you write all of it.

1. Run `./tla check drills/reps/10-write-the-cfg`. TLC stops before the first state because a constant has no value.
2. Fill gap g1 in `PhoneBooths.cfg` with the cfg the course grades with:
   - the behavior spec `Spec`;
   - `Staff` is the set of model values `ada`, `bo` and `cy`; `Booths` is `north` and `south`; `Free` is a model value of its own;
   - the invariants `TypeOK` and `OneBoothEach`;
   - the symmetry set `Symmetry`, which the module defines.
3. Run the check. Both invariants must hold, both actions must fire, and `AllBusy` must be reached.

`./tla` grades the outcome, not the lines of your cfg: a cfg with smaller sets, or with no invariants at all, can also pass. So check yours against the list above, line by line, before you open the solution.

A model value is a name that equals only itself. In a cfg you write `Free = Free` to make one. Run once without the `SYMMETRY` line and compare the distinct-state counts. Is it safe here to treat `ada` and `bo` as interchangeable? Say why in one sentence.

Hints: `drills/HINTS.md`, under "rep-10 hint 1" to "hint 3". The solution is in `solutions/drills/reps/10-write-the-cfg/`; open it after you have an answer of your own. If this felt slow, revisit lesson 05-05.

Done when: `./tla check drills/reps/10-write-the-cfg` prints "goal met: pass".
