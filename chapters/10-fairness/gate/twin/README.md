<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-gate-twin · The shared charger

**Tier:** twin. **Time:** about 90 minutes. Graded by `./tla check --gate 10 --twin`. No AI for this one: write the spec, the properties and the fairness yourself.

## The requirement

A small depot has one electric-vehicle charger and `N` parking bays, numbered 1 to `N`. The car in a bay asks for a charge at most once at a time. A car may ask whenever it is not asking already and not charging. Nobody has to ask for anything.

While no car is plugged in, the grid operator may cut the charger's power to shed load. The power comes back by itself. Nothing has to make the operator cut it, and it is never cut in the middle of a charge.

A controller shares the charger out round-robin. It always looks at one bay, the bay whose turn it is, starting at bay 1. While the charger is free:

- if the car in the bay whose turn it is is asking and the charger has power, the controller plugs it in, and it stops asking;
- if that car is not asking, the controller moves the turn on to the next bay, from `N` back to 1, whether the charger has power or not.

When a charge finishes, the charger is free again and the turn moves on to the next bay, so a car that asks again straight away waits for everyone else.

The depot manager has two requirements, and you write both. `Safety`: **cars are served strictly in turn.** `Liveness`: **every car that asks eventually charges.**

`Liveness` needs fairness. Give `Spec` only fairness you can name a mechanism for: on what the controller and the charger do, and on the grid only where something real brings the power back. No fairness on the cars, and none on cutting the power. Use weak fairness wherever an action stays enabled until it happens, and strong fairness only where the counterexample under weak fairness shows an action that flickers. For each conjunct, write a comment naming the real mechanism that keeps the promise and what would break it, the way lesson 10-05 does.

## Required interface

| Item | Value |
|---|---|
| Module | `ChargingStation` (in `ChargingStation.tla`) |
| CONSTANTS | `N` (the grader uses 3) |
| VARIABLES | `queued`, `turn`, `charging`, `powered` |
| Supplied | `Bays`, `Succ(c)`, `vars`, `Next`, the witness `FullLot` |
| You write | `TypeOK`, `Init`, `Spec`, and the actions `Arrive(c)`, `Plug`, `Pass`, `Unplug`, `PowerCut`, `PowerBack` |
| Values | `queued` is a set of bays; `turn` is a bay; `charging` is the bay whose car is charging, or 0 while the charger is free; `powered` is a Boolean |
| Properties (`ChargingStationProps.tla`) | `Safety`, a state predicate; `Liveness`, a temporal formula |

## What the grader checks

1. Every name in the table exists.
2. Your own `ChargingStation.cfg` passes, with every action firing and `FullLot` reached.
3. Hidden invariants about turns, the queue and the power, and hidden liveness properties about cars and the charger, hold on your spec, under your `Spec`.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: the last bay charging, the charger free with the turn on a bay whose car is not asking while another car asks, the power cut while the car whose turn it is is asking, and the full lot.
6. Your `Safety` and `Liveness` hold on the reference spec, and are violated by every hand mutant and every systematic mutant that the reference properties catch. A hand mutant that survives is named, with the lesson to revisit.

**What a pass does not show.** The grader checks that your fairness is enough. It does not check that it is no more than the system has: strong fairness on every controller action, or fairness on `Arrive`, still passes. So this gate is not a mastery signal for choosing the least fairness. Before you call it done, run this self-check:

1. Replace each `SF_` in your `Spec` with `WF_`, one at a time, and run `ChargingStationProps.cfg`. If `Liveness` still passes, the strong fairness was an assumption you did not need: keep it weak.
2. Delete any fairness on `Arrive(c)` or `PowerCut`. If `Liveness` still passes, it was never needed. If it fails, your spec is leaning on the cars or on the power being cut, and that is the bug.
3. For every conjunct that survives, check that its comment names a mechanism and what breaks it. "Check your explanation" for 10-05 in `HINTS.md` is how you grade those comments.

`ChargingStationProps.cfg` checks your two properties on your own spec. Run it while you work:

```sh
./tla check chapters/10-fairness/gate/twin/ChargingStationProps.cfg
./tla check --gate 10 --twin
```

Hints: `HINTS.md`, under "10-gate-twin hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help".
