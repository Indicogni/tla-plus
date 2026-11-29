---
id: D2-twin
tier: drill
minutes: 120
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# D2 twin · One soldering iron

**Tier:** mastery drill twin, timed. **Time:** two hours, from a skeleton: names and `Next` given, nothing else. **Grading:** `./tla check --drill 2 --twin` (see "The clock and the grade"). No AI and no hints for this one: it measures what you can do alone.

## The requirement

A repair café sets out `N` benches, numbered 0 to `N` − 1, round the walls of a hall, and owns one good soldering iron. The iron starts on bench 0 and goes round the hall one bench at a time, always the same way: from bench `b` to bench `b` + 1, and from the last bench back to bench 0. Carrying it, hot, in its stand takes a moment. Between leaving one bench and arriving at the next, the iron is on nobody's bench.

A volunteer whose repair needs a joint soldered starts waiting for the iron. While waiting, they may find another way (a crimp, a clip) and stop waiting, but not once the iron is on their bench: a waiting volunteer who has the iron solders. A volunteer who has the iron with nothing to solder passes it on. A volunteer who finishes a joint passes the iron on in the same moment, so nobody keeps it. The café never stalls: the iron keeps going round, whether or not anyone needs it.

Nobody owes the café a broken joint or a change of plan. Passing the iron on, receiving it, soldering and finishing are routine: assume the least fairness about them that keeps the promise below and keeps the iron going round, and no more.

The café's rule, which you write as `Safety`: **one joint at a time, and only with the iron on the bench.** The promise, which you write as `Liveness`: **no volunteer waits for ever**: a waiting volunteer eventually finds another way or gets the iron.

And the host's clipboard, which you turn into a mapping: **to the clipboard, a bench asks for the iron, and then either withdraws or has it on loan and returns it.** `GateRef.tla` states that clipboard, one step at a time, with its own `Liveness`. (The name is the engine's: it looks for the abstract spec of a refinement step in a file called `GateRef.tla`.) Read who is asking and who has the iron on loan off the café's variables, so that every step of the café is a step of the clipboard or a stutter.

## What you write

Everything marked GAP: helpers if you want them, `TypeOK`, `Init`, the six actions, `Spec` and the two witnesses in `SolderingIron.tla`; your cfg in `SolderingIron.cfg`; `Safety`, `Liveness` and `Ref` in `SolderingIronProps.tla`. Do not rename anything, do not change `Next`, and do not change `GateRef.tla` or `MCSolderingIron.tla`. The first run of each cfg stops with a TLC error: the skeleton is empty on purpose.

Each fairness conjunct of `Spec` is a `WF_` or `SF_` condition on an action, possibly under `\A`. The promise itself does not go into `Spec`: a `Spec` that assumes its own conclusion passes every check and argues nothing. The checks cannot always tell, so this rule is on your honour.

Write your fairness argument as comments above `Spec`, in gap g10: for each condition, the routine it stands for; for each action without one, why nobody owes it to you.

## Required interface

| Item | Value |
|---|---|
| Module | `SolderingIron` (in `SolderingIron.tla`) |
| CONSTANTS | `N` (your cfg uses 3; the grader uses 4) |
| VARIABLES | `fixer` (`[Benches -> {"tinkering", "waiting", "soldering"}]`), `iron` (a bench), `moving` (`BOOLEAN`: the iron is on its way to bench `iron`) |
| Supplied | `vars`, `Benches == 0..(N - 1)`, `Next` |
| You write | `TypeOK`, `Init`, `Spec` (with its fairness); witnesses `LastBenchSoldering` (bench `N` − 1 is soldering) and `IronGoesRound` (the iron is on its way to bench 0) |
| Actions you write | `Need(b)`, `Manage(b)` (finds another way), `Solder(b)`, `Finish(b)`, `PassOn(b)` (pass on with nothing to solder), `Receive(b)` (the iron arrives) |
| Properties (`SolderingIronProps.tla`) | `Safety`, a state predicate; `Liveness`, a temporal formula |
| Mapping (`SolderingIronProps.tla`) | `Ref == INSTANCE GateRef WITH asking <- …, lent <- …` |

## What the grader checks

1. Every name in the table exists. (`Ref` and the witnesses are checked later, by the checks that use them.)
2. Your own `SolderingIron.cfg` passes, with every action firing and both witnesses reached. `MCSolderingIron.cfg` must also meet its goal: your fairness may not promise more than the mechanism gives.
3. Hidden checks hold on your spec: the types, the café's rule, that nothing the requirement allows is forbidden, which way and when the iron moves, who may solder and find another way, that finishing passes the iron on, that no volunteer waits for ever, that the iron keeps moving, and that your mapping sees who has the iron on loan.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: one bench soldering while every other volunteer waits, the iron on its way to a waiting bench, and a volunteer with the iron and nothing to solder while someone else waits.
6. Your `Safety` and `Liveness` hold on the reference spec, and between them catch every hand mutant and every systematic mutant that the reference properties catch. A hand mutant that survives is named, with the lesson to revisit.
7. Your spec implements `Ref!Spec` (every step is a clipboard step or a stutter) and satisfies `Ref!Liveness`. The clipboard's promise is checked on its own because the clipboard's `Spec` carries no fairness.

A pass means TLC found no violation in the grader's model (`N` = 4) under your fairness. It says nothing about larger halls.

Too little fairness shows up in the hidden checks or the refinement check. When the hidden checks report `hidden property ?` (a liveness check the engine cannot name yet), revisit lessons 10-02, 10-03 and 10-05. When the refinement check fails on `RefLiveness` (`ClipboardLiveness` in your own run), add 11-05; on `RefSpec` (`FollowsClipboard`), revisit 11-03 and 11-04.

Too much fairness shows up in your own run of `MCSolderingIron.cfg`, the course's check that your fairness rules out no behavior that strong fairness on your four routine steps allows. If it fails, your `Spec` rules out something real, such as a session in which nobody needs to solder.

## The clock and the grade

Note the time, then write. Stop when you are done, or when two hours are up, whichever comes first.

Grade it with `./tla check --drill 2 --twin`. It runs the steps above and ends "gate passed" or "gate not passed"; a pass is recorded in `./tla progress`, so the progress page can count it as a mastery item. `./tla check drills/mastery/D2/twin` runs only your own cfgs, nothing hidden: useful while you write, but not a grade. A pass within the two hours is a pass of the drill; a pass that took longer is a pass of the spec, so write down how long it took. The grader does not see the clock.

The reference solution, its fairness argument (`EXPLAIN.md`, with a good and a weak justification), the hidden checks and the mutants are in `solutions/drills/mastery/D2/twin/`; open them only after your attempt.

Afterwards, optionally, in your notes: which component at your job passes ownership round a ring, a round-robin scheduler or a token or lease that moves between nodes, and what real mechanism plays the part of your fairness conditions?
