<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-gate-twin · The deli counter

**Tier:** twin. **Time:** about 90 minutes. Graded by `./tla check --gate 09 --twin`. No AI for this one: write the spec, the properties and the assumption yourself.

## The requirement

A deli has a long counter with stations 1 to `Stations`. A customer at a station takes a ticket and waits at that station's serving window. One clerk walks along behind the counter. The clerk starts at station 1, walking right, with no tickets out and every window shut.

Taking a ticket at a station makes that station wait for the clerk. A station where a ticket is already out hands out no second one, and neither does the station where the clerk stands.

When the clerk is at a waiting station, its window may open; opening it serves that station's ticket. An open window may shut again.

The clerk steps one station at a time, and only with their window shut and no ticket waiting at their own station. The clerk walks the counter end to end: while walking right and some station to the right is waiting, they may step right, and the same walking left. When stations are waiting, but none ahead and none at the clerk's own station, the clerk may turn round.

The owner has two requirements, and you write both. `Safety`: **no window is ever open with no clerk behind it.** `Liveness`: **every ticket is served**, which here means the window at that station opens, sooner or later.

`Liveness` will not hold of a spec that is allowed to stop. Write `Spec` with the assumption it needs, and say in a comment, in words the owner would accept, what that assumption claims about the clerk.

## Required interface

| Item | Value |
|---|---|
| Module | `DeliCounter` (in `DeliCounter.tla`) |
| CONSTANTS | `Stations` (the grader uses 3) |
| VARIABLES | `clerk`, `heading`, `tickets`, `window` |
| Supplied | `Places`, `vars`, `Next`, the witness `ServedLastStation` |
| You write | `TypeOK`, `Init`, `Spec`, and the actions `TakeTicket(s)`, `OpenWindow`, `ShutWindow`, `StepRight`, `StepLeft`, `TurnAround` |
| Values | `clerk` and `tickets` use stations in `Places`; `heading` is `"right"` or `"left"`; `window[s]` is `"open"` or `"shut"` |
| Properties (`DeliCounterProps.tla`) | `Safety`, a state predicate; `Liveness`, a temporal formula |

## What the grader checks

1. Every name in the table exists.
2. Your own `DeliCounter.cfg` passes, with every action firing and `ServedLastStation` reached.
3. Hidden checks hold on your spec, under your `Spec`: invariants about the windows and about the start, a property that the clerk turns round only when some station is waiting, and a liveness property about tickets.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: the last station served, the clerk back at station 1 after turning, and every station waiting at once.
6. Your `Safety` and `Liveness` hold on the reference spec, and are violated by every hand mutant and every systematic mutant that the reference properties catch. A hand mutant that survives is named, with the lesson to revisit.

`DeliCounterProps.live.cfg` checks your two properties on your own spec. Run it while you work:

```sh
./tla check chapters/09-eventually/gate/twin/DeliCounterProps.live.cfg
./tla check --gate 09 --twin
```

Hints: `HINTS.md`, under "09-gate-twin hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help".
