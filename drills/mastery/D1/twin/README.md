---
id: D1-twin
tier: drill
minutes: 120
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# D1 twin · The airlock

**Tier:** mastery drill twin, timed. **Time:** two hours, from a skeleton: names and `Next` given, nothing else. **Grading:** `./tla check --drill 1 --twin` (see "The clock and the grade"). No AI and no hints for this one: it measures what you can do alone.

## The requirement

A space station has an airlock (a teaching model, not an airlock design): a small room with an inner hatch to the station and an outer hatch to space. An operator works the two hatches and the pumps that empty the airlock of air and fill it again. Today `Crew` crew members are going outside, every one of them. The airlock holds at most `Capacity` people at once.

The shift starts with air in the airlock, both hatches shut and everyone in the station. A crew member moves into the airlock through an open inner hatch, and out into space through an open outer hatch. This model covers only the way out; coming back in is another shift's spec.

The operator follows standing orders. Open the inner hatch only when someone is waiting and the airlock has room; close it once nobody is waiting or the airlock is full. Pump down only with someone in the airlock. Open the outer hatch only with someone in the airlock, and close it once the airlock is empty. Let the air back in only to an empty airlock. Air moves only while both hatches are shut. Once everyone is outside, the airlock rests (`Rest` changes nothing; it is there so that TLC does not report the finished shift as a deadlock). The operator does not stop while there is work to do.

The flight controller's rule, which you write as `Safety`: **a hatch opens only onto the atmosphere on its own side, the two hatches are never open together, and the airlock is never overfull.** The crew's promise, which you write as `Liveness`: **everyone gets outside.**

## What you write

Everything marked GAP: helpers if you want them, `TypeOK`, `Init`, the nine actions, `Spec` with the fairness your promise needs, and the two witnesses in `Airlock.tla`; your cfg in `Airlock.cfg`; `Safety` and `Liveness` in `AirlockProps.tla`. Do not rename anything and do not change `Next`. The first run of either cfg stops with a TLC error: the skeleton is empty on purpose.

Each fairness conjunct of `Spec` is a `WF_` or `SF_` condition on an action, possibly under `\A`. The promise itself does not go into `Spec`: a `Spec` that assumes its own conclusion passes every check and argues nothing. The checks cannot always tell, so this rule is on your honour. Write your fairness argument as comments above `Spec`, in gap g13: for each condition, the real mechanism it stands for.

## Required interface

| Item | Value |
|---|---|
| Module | `Airlock` (in `Airlock.tla`) |
| CONSTANTS | `Crew` (the grader uses `{c1, c2, c3}`, model values), `Capacity` (the grader uses 2) |
| VARIABLES | `pressure` (`"air"` or `"vacuum"`), `innerOpen`, `outerOpen` (`BOOLEAN`), `where` (`[Crew -> {"station", "airlock", "outside"}]`) |
| Supplied | `vars`, `Next` |
| You write | `TypeOK`, `Init`, `Spec`; witnesses `OneOutside` (someone is outside) and `AllOutside` (everyone is outside) |
| Actions you write | `OpenInner`, `CloseInner`, `PumpDown`, `OpenOuter`, `CloseOuter`, `Repressurize`, `Rest` (no parameters); `Enter(c)`, `StepOut(c)` |
| Properties (`AirlockProps.tla`) | `Safety`, a state predicate; `Liveness`, a temporal formula |

## What the grader checks

1. Every name in the table exists.
2. Your own `Airlock.cfg` passes, with every action firing and both witnesses reached.
3. Hidden checks hold on your spec: the types, the flight controller's rule, the operator's standing orders, that air moves only behind shut hatches, that the crew use open hatches and only go out, and that everyone gets outside.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a full airlock pumping down while someone still waits in the station, the last person alone in the airlock with the outer hatch open, and everyone outside with the airlock refilled and both hatches shut.
6. Your `Safety` and `Liveness` hold on the reference spec, and between them catch every hand mutant and every systematic mutant that the reference properties catch. A hand mutant that survives is named, with the lesson to revisit.

A pass means TLC found no violation in the grader's model (three crew members, an airlock for two) under your fairness. It says nothing about larger crews or airlocks.

The hidden checks are where a missing standing order or too little fairness shows up. A missing order is named, with its lesson. When they report `hidden property ?` (a liveness check the engine cannot name yet), the cause is too little fairness or a guard stricter than the standing orders: reread the orders, then revisit lessons 10-02, 10-03 and 10-05.

## The clock and the grade

Note the time, then write. Stop when you are done, or when two hours are up, whichever comes first.

Grade it with `./tla check --drill 1 --twin`. It runs the steps above and ends "gate passed" or "gate not passed"; a pass is recorded in `./tla progress`, so the progress page can count it as a mastery item. `./tla check drills/mastery/D1/twin` runs only your own cfgs, nothing hidden: useful while you write, but not a grade. A pass within the two hours is a pass of the drill; a pass that took longer is a pass of the spec, so write down how long it took. The grader does not see the clock.

The reference solution, its fairness argument (`EXPLAIN.md`, with a good and a weak justification), the hidden checks and the mutants are in `solutions/drills/mastery/D1/twin/`; open them only after your attempt.

Afterwards, optionally, in your notes: which process at your job must finish every item in a batch, and what real mechanism plays the part of your fairness condition?
