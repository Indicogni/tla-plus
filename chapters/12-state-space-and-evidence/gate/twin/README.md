<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-gate-twin · The primary handoff

**Tier:** twin. **Time:** about 60 minutes. Graded by `./tla check --gate 12 --twin`. No AI for this one: write the reductions, the claim and the invariant yourself.

## The requirement

`PrimaryHandoff.tla` is complete: three database replicas, exactly one of which starts as the primary. A backup may put itself forward as a candidate, and may withdraw. The primary hands its role to a candidate by stepping down, pointing the directory at the candidate, and sending it a handoff message; the candidate becomes primary when the message arrives. A counter, `changes`, records every step for the operations dashboard. The operator's requirement is `OnePrimary`: **at most one replica is primary.**

TLC cannot finish: the counter never repeats, so the state space is infinite. A teammate made the check finish with `CONSTRAINT QuickCap`, which stops after one change. `./tla` reports a coverage gap.

Your three jobs:

1. **Make it checkable, soundly.** Replace the cap with reductions that lose no violation of `OnePrimary`: a view and a symmetry set. Define their operators in the `Reductions` gap of `PrimaryHandoff.tla`, and use them in `PrimaryHandoff.cfg`. Your cfg must pass with every action firing, `HandoffWithRival` and `HandoffToWithdrawn` reached, and the grader's state budget, `WithinBudget`, holding.
2. **Write the claim.** In `CLAIM.md`, one sentence a sceptical teammate could check against your cfg, and why each reduction loses no violation of `OnePrimary`. The grader does not read it; compare it with "12-gate-twin check your claim" in `HINTS.md`.
3. **Find an inductive invariant.** In `PrimaryHandoffProps.tla`, write `Safety`: a state predicate over `role`, `directory` and `net` that implies `OnePrimary`, holds in every initial state, and that no step can break from any typed state where it holds.

Do not change the actions, `OnePrimary`, the witnesses, `WithinBudget`, the cfg lines outside the gap, or anything below the line in `PrimaryHandoffProps.tla`.

## Required interface

| Item | Value |
|---|---|
| Module | `PrimaryHandoff` (in `PrimaryHandoff.tla`) |
| CONSTANTS | `Replicas` (the grader uses `{r1, r2, r3}`) |
| VARIABLES | `role`, `directory`, `net`, `changes` |
| Supplied | `vars`, `TypeOK`, `Init`, `Nominate(r)`, `Withdraw(r)`, `HandOff(r, c)`, `TakeOver(c)`, `Next`, `Spec`, `OnePrimary`, `QuickCap`, `HandoffWithRival`, `HandoffToWithdrawn`, `WithinBudget` |
| You write (`PrimaryHandoff.tla`, `PrimaryHandoff.cfg`) | a view operator and a symmetry-set operator, named as you like, and the cfg lines that use them |
| Property (`PrimaryHandoffProps.tla`) | `Safety`, a state predicate; `GradeInit`, `GradeSpec` and `GradeBound` are supplied, and the grader checks that they are unchanged |

## What the grader checks

1. Every name in the table exists.
2. Your own `PrimaryHandoff.cfg` passes, with every action firing, both witnesses reached and `WithinBudget` holding. This is where job 1 is graded. If it fails here, revisit 12-02 (constraints and views) and 12-03 (symmetry); `./tla` prints a lesson to revisit only for steps 3 to 6. <!-- lint-allow: number reason=grader step numbers (AUTHORING 7.8), not counts -->
3. Hidden checks hold on your spec, starting from every typed state where your `Safety` holds and taking a step or two: `Safety` still holds, and `OnePrimary` holds. The grader uses its own copies of `GradeInit`, `GradeSpec` and `GradeBound` here, and fails if yours no longer say the same thing.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: your `Safety` allows every initial state, a handoff on its way while another replica is a candidate, and a primary surrounded by candidates.
6. Your `Safety`, checked the same way, holds on the reference spec and is violated by every hand mutant and every systematic mutant that the reference invariant catches. A hand mutant that survives is named, with the lesson to revisit.

The grader cannot prove your reductions sound. It checks what cutting or unsound reductions usually break. `WithinBudget` is exactly the number of distinct states the protocol has once the counter and the replica names stop mattering, so a check without a symmetry set, which keeps the names, does not fit in it. A cap keeps the counter, so one protocol state can count more than once; the teammate's cap fits only because it stops before any handoff arrives. A constraint that cuts the search misses `HandoffToWithdrawn` or leaves an action unfired. A cap set beyond the deepest state cuts nothing and passes; leave it out anyway, because your claim would have to name it. The argument that your reductions are sound goes in `CLAIM.md`.

Run it from the repository root:

```sh
./tla check --gate 12 --twin
```

Hints: `HINTS.md`, under "12-gate-twin hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help".
