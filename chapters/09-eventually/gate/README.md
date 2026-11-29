<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-gate · The dumbwaiter

**Tier:** gate. **Time:** about 90 minutes. Graded by `./tla check --gate 09`. No AI for this one: write the spec, the properties and the assumption yourself.

## The requirement

A house has a dumbwaiter: a small lift that carries trays between floors 1 to `Top`. Each floor has a call button and a hatch onto the shaft. The car starts at floor 1, sweeping up, with no calls and every hatch closed.

Pressing the button on a floor makes that floor wait for the car. A button on a floor that is already waiting does nothing, and so does the button on the floor where the car is.

When the car is at a waiting floor, its hatch there may open; opening it answers that floor's call. An open hatch may close again.

The car moves one floor at a time, and only with its hatch closed and no call waiting at its own floor. It sweeps: while it is sweeping up and some floor above it is waiting, it may go up one floor, and the same going down. When floors are waiting, but none ahead in its sweep and none at its own floor, it may turn round.

The owner has two requirements, and you write both. `Safety`: **no hatch is ever open onto an empty shaft.** `Liveness`: **every call is answered**, which here means the hatch at that floor opens, sooner or later.

`Liveness` will not hold of a spec that is allowed to stop. Write `Spec` with the assumption it needs, and say in a comment, in words the owner would accept, what that assumption claims about the dumbwaiter.

## Required interface

| Item | Value |
|---|---|
| Module | `Dumbwaiter` (in `Dumbwaiter.tla`) |
| CONSTANTS | `Top` (the grader uses 3) |
| VARIABLES | `car`, `dir`, `calls`, `hatch` |
| Supplied | `Floors`, `vars`, `Next`, the witness `ServedTop` |
| You write | `TypeOK`, `Init`, `Spec`, and the actions `Call(f)`, `Open`, `Close`, `Up`, `Down`, `Turn` |
| Values | `car` and `calls` use floors in `Floors`; `dir` is `"up"` or `"down"`; `hatch[f]` is `"open"` or `"closed"` |
| Properties (`DumbwaiterProps.tla`) | `Safety`, a state predicate; `Liveness`, a temporal formula |

## What the grader checks

1. Every name in the table exists.
2. Your own `Dumbwaiter.cfg` passes, with every action firing and `ServedTop` reached.
3. Hidden checks hold on your spec, under your `Spec`: invariants about the hatches and about the start, a property that the car turns round only when some floor is waiting, and a liveness property about calls.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: the top floor served, the car back at floor 1 after turning, and every floor waiting at once.
6. Your `Safety` and `Liveness` hold on the reference spec, and are violated by every hand mutant and every systematic mutant that the reference properties catch. A hand mutant that survives is named, with the lesson to revisit.

`DumbwaiterProps.live.cfg` checks your two properties on your own spec. Run it while you work:

```sh
./tla check chapters/09-eventually/gate/DumbwaiterProps.live.cfg
./tla check --gate 09
```

Hints: `HINTS.md`, under "09-gate hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help". The twin, in `twin/`, is the same task in another domain: take it at least a day after a failed attempt here.
