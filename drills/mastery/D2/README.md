---
id: D2
tier: drill
minutes: 120
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# D2 · One hosepipe

**Tier:** mastery drill, timed. **Time:** two hours, from a skeleton: names and `Next` given, nothing else. **Grading:** `./tla check --drill 2` (see "The clock and the grade"). No AI and no hints for this one: it measures what you can do alone.

## The requirement

An allotment has `N` plots, numbered 0 to `N` − 1, round a circular path, and one hosepipe on a wheeled reel. The hose starts at plot 0 and goes round the path one plot at a time, always the same way: from plot `p` to plot `p` + 1, and from the last plot back to plot 0. Wheeling it takes a moment. Between leaving one plot and arriving at the next, the hose is in nobody's hands.

A gardener who wants to water starts waiting for the hose. While waiting, they may give up (it rained), but not once the hose is at their plot: a waiting gardener who has the hose waters. A gardener who has the hose with nothing to water wheels it on. A gardener who finishes watering wheels the hose on in the same moment, so nobody keeps it. The allotment never stalls: the hose keeps going round, whether or not anyone wants it.

Nobody owes the allotment a wish to water or a change of plan. Wheeling the hose on, collecting it, watering and finishing are routine: assume the least fairness about them that keeps the promise below and keeps the hose going round, and no more.

The society's rule, which you write as `Safety`: **one plot watering at a time, and only from the hose.** The promise, which you write as `Liveness`: **no gardener waits for ever**: a waiting gardener eventually gives up or gets the hose.

And the society's rota, which you turn into a mapping: **to the rota, a plot asks for a turn with the hose, and then either cancels or has its turn and ends it.** `GateRef.tla` states that rota, one step at a time, with its own `Liveness`. (The name is the engine's: it looks for the abstract spec of a refinement step in a file called `GateRef.tla`.) Read who is waiting and whose turn it is off the allotment's variables, so that every step of the allotment is a step of the rota or a stutter.

## What you write

Everything marked GAP: helpers if you want them, `TypeOK`, `Init`, the six actions, `Spec` and the two witnesses in `Hosepipe.tla`; your cfg in `Hosepipe.cfg`; `Safety`, `Liveness` and `Ref` in `HosepipeProps.tla`. Do not rename anything, do not change `Next`, and do not change `GateRef.tla` or `MCHosepipe.tla`. The first run of each cfg stops with a TLC error: the skeleton is empty on purpose.

Each fairness conjunct of `Spec` is a `WF_` or `SF_` condition on an action, possibly under `\A`. The promise itself does not go into `Spec`: a `Spec` that assumes its own conclusion passes every check and argues nothing. The checks cannot always tell, so this rule is on your honour.

Write your fairness argument as comments above `Spec`, in gap g10: for each condition, the routine it stands for; for each action without one, why nobody owes it to you.

## Required interface

| Item | Value |
|---|---|
| Module | `Hosepipe` (in `Hosepipe.tla`) |
| CONSTANTS | `N` (your cfg uses 3; the grader uses 4) |
| VARIABLES | `gardener` (`[Plots -> {"idle", "waiting", "watering"}]`), `hose` (a plot), `carried` (`BOOLEAN`: the hose is on its way to plot `hose`) |
| Supplied | `vars`, `Plots == 0..(N - 1)`, `Next` |
| You write | `TypeOK`, `Init`, `Spec` (with its fairness); witnesses `LastPlotWatering` (plot `N` − 1 is watering) and `HoseGoesRound` (the hose is on its way to plot 0) |
| Actions you write | `Want(p)`, `GiveUp(p)`, `Water(p)`, `Done(p)`, `WheelOn(p)` (wheel on with nothing to water), `Collect(p)` (the hose arrives) |
| Properties (`HosepipeProps.tla`) | `Safety`, a state predicate; `Liveness`, a temporal formula |
| Mapping (`HosepipeProps.tla`) | `Ref == INSTANCE GateRef WITH wants <- …, turn <- …` |

## What the grader checks

1. Every name in the table exists. (`Ref` and the witnesses are checked later, by the checks that use them.)
2. Your own `Hosepipe.cfg` passes, with every action firing and both witnesses reached. `MCHosepipe.cfg` must also meet its goal: your fairness may not promise more than the mechanism gives.
3. Hidden checks hold on your spec: the types, the society's rule, that nothing the requirement allows is forbidden, which way and when the hose moves, who may water and give up, that finishing wheels the hose on, that no gardener waits for ever, that the hose keeps moving, and that your mapping sees whose turn it is.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: one plot watering while every other gardener waits, the hose on its way to a waiting plot, and a gardener with the hose and nothing to water while someone else waits.
6. Your `Safety` and `Liveness` hold on the reference spec, and between them catch every hand mutant and every systematic mutant that the reference properties catch. A hand mutant that survives is named, with the lesson to revisit.
7. Your spec implements `Ref!Spec` (every step is a rota step or a stutter) and satisfies `Ref!Liveness`. The rota's promise is checked on its own because the rota's `Spec` carries no fairness.

A pass means TLC found no violation in the grader's model (`N` = 4) under your fairness. It says nothing about larger allotments.

Too little fairness shows up in the hidden checks or the refinement check. When the hidden checks report `hidden property ?` (a liveness check the engine cannot name yet), revisit lessons 10-02, 10-03 and 10-05. When the refinement check fails on `RefLiveness` (`RotaLiveness` in your own run), add 11-05; on `RefSpec` (`FollowsRota`), revisit 11-03 and 11-04.

Too much fairness shows up in your own run of `MCHosepipe.cfg`, the course's check that your fairness rules out no behavior that strong fairness on your four routine steps allows. If it fails, your `Spec` rules out something real, such as a morning on which nobody wants to water.

## The clock and the grade

Note the time, then write. Stop when you are done, or when two hours are up, whichever comes first.

Grade it with `./tla check --drill 2`. It runs the steps above and ends "gate passed" or "gate not passed"; a pass is recorded in `./tla progress`, so the progress page can count it as a mastery item. `./tla check drills/mastery/D2` runs only your own cfgs, nothing hidden: useful while you write, but not a grade. A pass within the two hours is a pass of the drill; a pass that took longer is a pass of the spec, so write down how long it took. The grader does not see the clock.

The twin, in `twin/`, is the same task in another domain: take it at least a day later, with the clock running again. The reference solution, its fairness argument (`EXPLAIN.md`, with a good and a weak justification), the hidden checks and the mutants are in `solutions/drills/mastery/D2/`; open them only after your attempt.

Afterwards, optionally, in your notes: which component at your job passes ownership round a ring, a round-robin scheduler or a token or lease that moves between nodes, and what real mechanism plays the part of your fairness conditions?
