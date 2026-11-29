<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 04-gate-twin · The odometer

**Tier:** twin. **Time:** about 60 minutes. Graded by `./tla check --gate 04 --twin`. No AI for this one: write the actions, the spec and the property yourself.

## The requirement

A car's dashboard has two distance counters. The odometer counts every kilometre the car has ever driven. The trip meter counts the kilometres since you last reset it.

Turning the key switches the engine on, or off. It changes nothing else. While the engine is on, the car may drive one kilometre at a time: both counters go up by one, up to `MaxKm`; the model stops counting there.

With the engine on, the trip button sets the trip meter back to 0. With the engine off the dashboard is dark, and the button does nothing at all. It never changes the odometer or the key.

The regulator's one requirement, which you write as `Safety`: **the odometer changes only when the car is driven.** TLA sees steps, not wheels turning: a step counts as driving when your `Drive` allows it. Turning the regulator's sentence into a formula is your job.

The skeleton gives you the variables, `TypeOK`, `Init`, the witness `TripBehind`, and the three action names. Write the three action bodies, `Next` and `Spec` in `Odometer.tla`, and `Safety` in `OdometerProps.tla`. Do not rename anything.

## Required interface

| Item | Value |
|---|---|
| Module | `Odometer` (in `Odometer.tla`) |
| CONSTANTS | `MaxKm` (the grader uses 3) |
| VARIABLES | `ignition`, `total`, `trip` |
| Supplied | `vars`, `TypeOK`, `Init`, `TripBehind` |
| You write | `TurnKey`, `Drive`, `PressTrip` (no parameters), `Next`, `Spec` |
| Property (`OdometerProps.tla`) | `Safety`, a property |

## What the grader checks

1. Every name in the table exists.
2. Your own `Odometer.cfg` passes, with every action firing and `TripBehind` reached.
3. Hidden properties about the two counters and the key hold on your spec, and so do hidden invariants: one about the two counters, and three that say a key turn, a kilometre of driving and a trip reset each work whenever the requirement says they can. The same step checks the box in your `Spec`: every variable must be in its subscript. A variable left out fails the step, with lesson 04-03 to revisit, because the box then allows that variable to change at any time. Write the subscript as a tuple of the variables, as lesson 04-03 does: the check reads the tuple as written, so a variable that sits inside a record or a function in the subscript counts as left out, even where that box would mean the same.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a reset trip meter behind the odometer, a parked car that has been driven, and a car driving on after a reset.
6. Your `Safety` holds on the reference spec, and is violated by every hand mutant: a teammate's version of the dashboard with one realistic bug. A hand mutant that survives is named, with the lesson to revisit. The engine also tries its own systematic mutants, but only those the reference `Safety` catches count, and for this dashboard the hand mutants do the grading.

Run the grader from the repository root:

```sh
./tla check --gate 04 --twin
```

Hints: `HINTS.md`, under "04-gate-twin hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help".
