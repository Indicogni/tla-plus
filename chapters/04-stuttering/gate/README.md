<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 04-gate · The lap display

**Tier:** gate. **Time:** about 60 minutes. Graded by `./tla check --gate 04`. No AI for this one: write the actions, the spec and the property yourself.

## The requirement

A sports stopwatch has two buttons and two displays. The big display shows the running time; the small one, the lap display, shows a time you chose to keep.

The Start/Stop button starts a stopped watch and stops a running one. It changes nothing else. While the watch runs, the time goes up one tick at a time, up to `MaxTime` ticks; the model stops counting there.

The Lap/Reset button does two jobs. While the watch runs, it copies the running time onto the lap display, and the watch keeps running. While the watch is stopped, it resets: the running time and the lap display both go back to 0.

The coach's one requirement, which you write as `Safety`: **the lap display changes only when the Lap/Reset button is pressed.** TLA sees steps, not fingers on buttons: a step counts as a press of Lap/Reset when your `PressLap` allows it. Turning the coach's sentence into a formula is your job.

The skeleton gives you the variables, `TypeOK`, `Init`, the witness `LapRecorded`, and the three action names. Write the three action bodies, `Next` and `Spec` in `Stopwatch.tla`, and `Safety` in `StopwatchProps.tla`. Do not rename anything.

## Required interface

| Item | Value |
|---|---|
| Module | `Stopwatch` (in `Stopwatch.tla`) |
| CONSTANTS | `MaxTime` (the grader uses 3) |
| VARIABLES | `running`, `elapsed`, `lap` |
| Supplied | `vars`, `TypeOK`, `Init`, `LapRecorded` |
| You write | `PressStartStop`, `Tick`, `PressLap` (no parameters), `Next`, `Spec` |
| Property (`StopwatchProps.tla`) | `Safety`, a property |

## What the grader checks

1. Every name in the table exists.
2. Your own `Stopwatch.cfg` passes, with every action firing and `LapRecorded` reached.
3. Hidden properties about the running time, the lap display and the Start/Stop button hold on your spec, and so do hidden invariants: one about the two displays, and four that say a Start/Stop press, a tick, a lap and a reset each work whenever the requirement says they can. The same step checks the box in your `Spec`: every variable must be in its subscript. A variable left out fails the step, with lesson 04-03 to revisit, because the box then allows that variable to change at any time. Write the subscript as a tuple of the variables, as lesson 04-03 does: the check reads the tuple as written, so a variable that sits inside a record or a function in the subscript counts as left out, even where that box would mean the same.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a recorded lap, a stopped watch with time on it, and a watch still running after a lap.
6. Your `Safety` holds on the reference spec, and is violated by every hand mutant: a teammate's version of the stopwatch with one realistic bug. A hand mutant that survives is named, with the lesson to revisit. The engine also tries its own systematic mutants, but only those the reference `Safety` catches count, and for this stopwatch the hand mutants do the grading.

Run the grader from the repository root:

```sh
./tla check --gate 04
```

Hints: `HINTS.md`, under "04-gate hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help". The twin, in `twin/`, is the same task in another domain: take it at least a day after a failed attempt here.
