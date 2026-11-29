<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-gate · The leader lease

**Tier:** gate. **Time:** about 90 minutes. Graded by `./tla check --gate 13`. No AI for this one: write the spec, the cfg and the properties yourself.

## The requirement

A cluster of `Nodes` uses a lock service to pick its leader. The service grants one lease at a time, for `Duration` ticks. A running node may take the lease only when the service's current lease has run out. When it does, the service starts counting down from `Duration`, and so does the node's own copy. A node acts as leader exactly while its own copy has time left.

The leader may renew while it is running and its copy has time left: both countdowns start again from `Duration`. It may also step down: the lease is free at once, the service forgets it, and the node's copy is gone.

Time passes one tick at a time on every clock together, while any countdown is above zero, and no countdown goes below zero.

A running node may crash, as long as fewer than `MaxCrashes` crashes have happened. A crashed node loses everything in memory, including its copy of the lease, and later restarts with nothing. **The lock service cannot see crashes.** A crashed leader's lease runs out on the service's clock like any other.

The owner's two requirements: **never two leaders at once**, and **the cluster is never leaderless for good**. Turning them into `Safety` and `Liveness`, and choosing the fairness that `Liveness` needs, is your job. Assume only what operations can deliver: time passes, a crashed node is restarted, and a free lease is taken by somebody. Nothing forces a crash, a renewal or a stepping down.

Fill every gap in `LeaderLease.tla`, `LeaderLeaseProps.tla` and `LeaderLease.cfg`. Do not rename anything.

## Required interface

| Item | Value |
|---|---|
| Module | `LeaderLease` (in `LeaderLease.tla`) |
| CONSTANTS | `Nodes` (the grader uses `{n1, n2}`, model values), `Duration` (the grader uses 2), `MaxCrashes` (the grader uses 1) |
| VARIABLES | `holder` (a node, or `None`, which is `"none"`), `left` (`0..Duration`, the service's countdown), `belief` (`[Nodes -> 0..Duration]`, each node's copy), `up` (`[Nodes -> BOOLEAN]`), `crashes` (`0..MaxCrashes`) |
| Supplied | `None`, `Dec`, `vars`, `Next`, the witness `LeaderAfterCrash` |
| You write | `TypeOK`, `Init`, `Spec` (with its fairness) |
| Actions you write | `Acquire(n)`, `Renew(n)`, `Release(n)` (stepping down), `Tick`, `Crash(n)`, `Restart(n)` |
| Properties (`LeaderLeaseProps.tla`) | `Safety`, a state predicate; `Liveness`, a temporal formula |
| Your cfg (`LeaderLease.cfg`) | the grader's constants and `TypeOK`; it must pass with every action firing and `LeaderAfterCrash` reached, deadlock checking on |

## What the grader checks

1. Every name in the table exists.
2. Your own `LeaderLease.cfg` passes, with every action firing and `LeaderAfterCrash` reached.
3. Hidden properties hold on your spec: what the service knows about the leader, how a node's copy compares with the service's countdown, what a crash forgets, what renewing and stepping down do, when the lease may change hands, and, under your fairness, that the cluster is never leaderless for good.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a lease that runs out under a crashed leader, a leader after the crash, and a full lease in a leader's hands.
6. Your `Safety` and `Liveness` hold on the reference spec, and between them catch every hand mutant and every systematic mutant that the reference properties catch. A hand mutant that survives is named, with the lesson to revisit.

The hidden-property step checks that your fairness is enough for the owner's second requirement. Nothing checks that it is the weakest that works, or that each conjunct is something operations can deliver. Argue that in `NOTES.md`, one line per fairness conjunct.

Run it from the repository root:

```sh
./tla check --gate 13
```

Hints: `HINTS.md`, under "13-gate hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help". The twin, in `twin/`, is the same task in another domain: take it at least a day after a failed attempt here.
