---
id: D1
tier: drill
minutes: 120
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# D1 · The canal lock

**Tier:** mastery drill, timed. **Time:** two hours, from a skeleton: names and `Next` given, nothing else. **Grading:** `./tla check --drill 1` (see "The clock and the grade"). No AI and no hints for this one: it measures what you can do alone.

## The requirement

A canal climbs a hill through a lock: a chamber with a gate at each end. Below the lower gate is the low reach of the canal; above the upper gate is the high reach. A keeper works the two gates and the sluices that fill and drain the chamber. This morning `Boats` boats wait on the low reach, and every one of them is going up. The chamber holds at most `Capacity` boats at once.

The morning starts with the chamber low, both gates shut and every boat below. A boat moves into the chamber through an open lower gate, and out onto the high reach through an open upper gate. Boats only go up.

The keeper follows standing orders. Open the lower gate only when a boat is waiting and the chamber has room; close it once nobody is waiting or the chamber is full. Fill only with a boat in the chamber. Open the upper gate only with a boat in the chamber, and close it once the chamber is empty. Drain only an empty chamber. Water moves only while both gates are shut. Once every boat is up, the lock rests (`Rest` changes nothing; it is there so that TLC does not report the finished morning as a deadlock). The keeper does not stop while there is work to do.

The waterway authority's rule, which you write as `Safety`: **a gate opens only onto water at its own level, the two gates are never open together, and the chamber is never overfull.** The skipper's promise, which you write as `Liveness`: **every boat gets up.**

## What you write

Everything marked GAP: helpers if you want them, `TypeOK`, `Init`, the nine actions, `Spec` with the fairness your promise needs, and the two witnesses in `CanalLock.tla`; your cfg in `CanalLock.cfg`; `Safety` and `Liveness` in `CanalLockProps.tla`. Do not rename anything and do not change `Next`. The first run of either cfg stops with a TLC error: the skeleton is empty on purpose.

Each fairness conjunct of `Spec` is a `WF_` or `SF_` condition on an action, possibly under `\A`. The promise itself does not go into `Spec`: a `Spec` that assumes its own conclusion passes every check and argues nothing. The checks cannot always tell, so this rule is on your honour. Write your fairness argument as comments above `Spec`, in gap g13: for each condition, the real mechanism it stands for.

## Required interface

| Item | Value |
|---|---|
| Module | `CanalLock` (in `CanalLock.tla`) |
| CONSTANTS | `Boats` (the grader uses `{b1, b2, b3}`, model values), `Capacity` (the grader uses 2) |
| VARIABLES | `level` (`"low"` or `"high"`), `lowerOpen`, `upperOpen` (`BOOLEAN`), `pos` (`[Boats -> {"below", "chamber", "above"}]`) |
| Supplied | `vars`, `Next` |
| You write | `TypeOK`, `Init`, `Spec`; witnesses `OneBoatUp` (some boat is above) and `AllBoatsUp` (every boat is above) |
| Actions you write | `OpenLower`, `CloseLower`, `Fill`, `OpenUpper`, `CloseUpper`, `Drain`, `Rest` (no parameters); `Enter(b)`, `Leave(b)` |
| Properties (`CanalLockProps.tla`) | `Safety`, a state predicate; `Liveness`, a temporal formula |

## What the grader checks

1. Every name in the table exists.
2. Your own `CanalLock.cfg` passes, with every action firing and both witnesses reached.
3. Hidden checks hold on your spec: the types, the authority's rule, the keeper's standing orders, that water moves only behind shut gates, that boats use open gates and only go up, and that every boat gets up.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a full chamber rising while a boat still waits below, the last boat alone in the chamber with the upper gate open, and every boat up with the chamber drained and both gates shut.
6. Your `Safety` and `Liveness` hold on the reference spec, and between them catch every hand mutant and every systematic mutant that the reference properties catch. A hand mutant that survives is named, with the lesson to revisit.

A pass means TLC found no violation in the grader's model (three boats, a chamber for two) under your fairness. It says nothing about longer queues or bigger chambers.

The hidden checks are where a missing standing order or too little fairness shows up. A missing order is named, with its lesson. When they report `hidden property ?` (a liveness check the engine cannot name yet), the cause is too little fairness or a guard stricter than the standing orders: reread the orders, then revisit lessons 10-02, 10-03 and 10-05.

## The clock and the grade

Note the time, then write. Stop when you are done, or when two hours are up, whichever comes first.

Grade it with `./tla check --drill 1`. It runs the steps above and ends "gate passed" or "gate not passed"; a pass is recorded in `./tla progress`, so the progress page can count it as a mastery item. `./tla check drills/mastery/D1` runs only your own cfgs, nothing hidden: useful while you write, but not a grade. A pass within the two hours is a pass of the drill; a pass that took longer is a pass of the spec, so write down how long it took. The grader does not see the clock.

The twin, in `twin/`, is the same task in another domain: take it at least a day later, with the clock running again. The reference solution, its fairness argument (`EXPLAIN.md`, with a good and a weak justification), the hidden checks and the mutants are in `solutions/drills/mastery/D1/`; open them only after your attempt.

Afterwards, optionally, in your notes: which process at your job must finish every item in a batch, and what real mechanism plays the part of your fairness condition?
