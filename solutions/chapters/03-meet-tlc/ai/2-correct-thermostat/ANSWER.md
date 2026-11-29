<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-ai2 · Answer

**Verdict: correct.** The message's claim is true, and it is scoped to what was checked.

**Evidence, sentence by sentence.**

- "TLC found no violation of `TypeOK` or `InBand`": confirmed by `./tla check 03-ai2`, with `Low = 18` and `High = 21`.
- "Every action fires": confirmed by `./tla`'s coverage line, `coverage: all 4 actions fired`.
- "The witnesses are both reached": confirmed, with a trace for each. `AtHighWhileHeating` matters most: it shows the pump really warms the room to the top of the band, so `InBand` is not passing because the room never moves.
- "What I did not check": accurate. In particular, the spec has no fairness, so "the pump eventually heats" does not hold: a behavior may start at `Low` and then do nothing forever. The message says so instead of claiming it. `MCHeatPump.live.cfg` in this folder checks the claim: `<>Heating` (read "eventually Heating") is violated, by a behavior that stutters in its initial state.

**The mutation report.** `InBand` kills every mutant that lets the reading move past `High` or below `Low`: the `<` to `<=` flip in `RoomWarms`, the `>` to `>=` flip in `RoomCools`, and the bound guards of those two actions replaced by `TRUE`. The survivors fall into three groups:

- A dropped disjunct of `Next` removes behaviors. No invariant can catch that, because fewer behaviors can only make an invariant easier to satisfy. The item's own cfg catches it another way: mutation runs turn deadlock checking off so that only the properties decide, but `HeatPump.cfg` keeps it on, and with any one of the four actions removed the pump gets stuck. `MCHeatPump.nowarms.cfg`, `.nocools.cfg`, `.nostart.cfg` and `.nostop.cfg` in this folder check that: each reports a deadlock.
- A `mode` guard replaced by `TRUE` (the room warms while idle, say, but still not past `High`) changes how the room behaves without leaving the band. `InBand` is not about that, and the requirement did not ask for it.
- `StartHeating`'s reading guard replaced by `TRUE` changes when heating starts: the pump may switch on at any reading, not only at `Low`. The room still cannot warm past `High`, so the band holds. Whether the pump should wait for `Low` is a design question the requirement leaves open.

If either of the last two mattered, it would need its own property.

**Three pieces of evidence for a review.** Coverage is full; the witness `AtHighWhileHeating` is reached; and every mutant that breaks the band is killed by `InBand`, with each survivor explained.
