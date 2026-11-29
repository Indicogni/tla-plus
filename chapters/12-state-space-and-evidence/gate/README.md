<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-gate · The lock service

**Tier:** gate. **Time:** about 60 minutes. Graded by `./tla check --gate 12`. No AI for this one: write the reductions, the claim and the invariant yourself.

## The requirement

`LockService.tla` is complete: a lock server and three client nodes. A node asks for the lock; when the lock is free, the server grants it to a waiting node by message; the node acquires it when the grant arrives, works, and releases it by message; the server frees the lock when the release arrives. A counter, `events`, records every protocol event for the operations dashboard. The owner's requirement is `OneHolder`: **at most one node holds the lock.**

TLC cannot finish: the counter never repeats, so the state space is infinite. A teammate made the check finish with `CONSTRAINT QuickCap`, which stops after two events. `./tla` reports a coverage gap: in the whole check, no node ever releases the lock.

Your three jobs:

1. **Make it checkable, soundly.** Replace the cap with reductions that lose no violation of `OneHolder`: a view and a symmetry set. Define their operators in the `Reductions` gap of `LockService.tla`, and use them in `LockService.cfg`. Your cfg must pass with every action firing, `HeldWhileOthersWait` and `ReleaseWhileAllWait` reached, and the grader's state budget, `WithinBudget`, holding.
2. **Write the claim.** In `CLAIM.md`, one sentence a sceptical teammate could check against your cfg, and why each reduction loses no violation of `OneHolder`. The grader does not read it; compare it with "12-gate check your claim" in `HINTS.md`.
3. **Find an inductive invariant.** In `LockServiceProps.tla`, write `Safety`: a state predicate over `pc`, `server` and `net` that implies `OneHolder`, holds in the initial state, and that no step can break from any typed state where it holds.

Do not change the actions, `OneHolder`, the witnesses, `WithinBudget`, the cfg lines outside the gap, or anything below the line in `LockServiceProps.tla`.

## Required interface

| Item | Value |
|---|---|
| Module | `LockService` (in `LockService.tla`) |
| CONSTANTS | `Nodes` (the grader uses `{n1, n2, n3}`), `Free` (a model value) |
| VARIABLES | `pc`, `server`, `net`, `events` |
| Supplied | `vars`, `TypeOK`, `Init`, `Ask(n)`, `Grant(n)`, `Acquire(n)`, `Release(n)`, `Reclaim(n)`, `Next`, `Spec`, `OneHolder`, `QuickCap`, `HeldWhileOthersWait`, `ReleaseWhileAllWait`, `WithinBudget` |
| You write (`LockService.tla`, `LockService.cfg`) | a view operator and a symmetry-set operator, named as you like, and the cfg lines that use them |
| Property (`LockServiceProps.tla`) | `Safety`, a state predicate; `GradeInit`, `GradeSpec` and `GradeBound` are supplied, and the grader checks that they are unchanged |

## What the grader checks

1. Every name in the table exists.
2. Your own `LockService.cfg` passes, with every action firing, both witnesses reached and `WithinBudget` holding. This is where job 1 is graded. If it fails here, revisit 12-02 (constraints and views) and 12-03 (symmetry); `./tla` prints a lesson to revisit only for steps 3 to 6. <!-- lint-allow: number reason=grader step numbers (AUTHORING 7.8), not counts -->
3. Hidden checks hold on your spec, starting from every typed state where your `Safety` holds and taking a step or two: `Safety` still holds, and `OneHolder` holds. The grader uses its own copies of `GradeInit`, `GradeSpec` and `GradeBound` here, and fails if yours no longer say the same thing.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: your `Safety` allows the initial state, a grant on its way, a lock held while others wait, and a release on its way.
6. Your `Safety`, checked the same way, holds on the reference spec and is violated by every hand mutant and every systematic mutant that the reference invariant catches. A hand mutant that survives is named, with the lesson to revisit.

The grader cannot prove your reductions sound. It checks what cutting or unsound reductions usually break. `WithinBudget` is exactly the number of distinct states the protocol has once the counter and the node names stop mattering, so a check without a symmetry set, which keeps the names, does not fit in it. A cap keeps the counter, so one protocol state can count more than once; the teammate's cap fits only because it stops before any node releases the lock. A constraint that cuts the search, or a view that merges states with different messages in flight, misses `ReleaseWhileAllWait` or leaves an action unfired. A cap set beyond the deepest state cuts nothing and passes; leave it out anyway, because your claim would have to name it. The argument that your reductions are sound goes in `CLAIM.md`.

Run it from the repository root:

```sh
./tla check --gate 12
```

Hints: `HINTS.md`, under "12-gate hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help". The twin, in `twin/`, is the same task in another domain: take it at least a day after a failed attempt here.
