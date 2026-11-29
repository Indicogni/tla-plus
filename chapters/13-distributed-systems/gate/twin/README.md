<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-gate-twin · Shard ownership

**Tier:** twin. **Time:** about 90 minutes. Graded by `./tla check --gate 13 --twin`. No AI for this one: write the spec, the cfg and the properties yourself.

## The requirement

One shard of a key-value store must be served by one server at a time. A placement service hands out an ownership lease for `Span` ticks, one at a time. A live server may claim the shard only when the current lease has run out. When it does, the placement service starts counting down from `Span`, and so does the server's own copy. A server serves the shard exactly while its own copy has time left.

The owner may extend its lease while it is alive and its copy has time left: both countdowns start again from `Span`. It may also hand the shard back: the lease is free at once, the placement service forgets it, and the server's copy is gone.

Time passes one tick at a time on every clock together, while any countdown is above zero, and no countdown goes below zero.

A live server may fail, as long as fewer than `MaxFailures` failures have happened. A failed server loses everything in memory, including its copy of the lease, and later recovers with nothing. **The placement service cannot see failures.** A failed owner's lease runs out on the service's clock like any other.

The owner of the store has two requirements: **never two servers serving the shard at once**, and **the shard is never left unserved for good**. Turning them into `Safety` and `Liveness`, and choosing the fairness that `Liveness` needs, is your job. Assume only what operations can deliver: time passes, a failed server recovers, and a free shard is claimed by somebody. Nothing forces a failure, an extension or a hand-back.

Fill every gap in `ShardOwner.tla`, `ShardOwnerProps.tla` and `ShardOwner.cfg`. Do not rename anything.

## Required interface

| Item | Value |
|---|---|
| Module | `ShardOwner` (in `ShardOwner.tla`) |
| CONSTANTS | `Servers` (the grader uses `{srv1, srv2}`, model values), `Span` (the grader uses 2), `MaxFailures` (the grader uses 1) |
| VARIABLES | `owner` (a server, or `Nobody`, which is `"nobody"`), `ticks` (`0..Span`, the placement service's countdown), `serving` (`[Servers -> 0..Span]`, each server's copy), `alive` (`[Servers -> BOOLEAN]`), `failures` (`0..MaxFailures`) |
| Supplied | `Nobody`, `Dec`, `vars`, `Next`, the witness `ServedAfterFailure` |
| You write | `TypeOK`, `Init`, `Spec` (with its fairness) |
| Actions you write | `Claim(s)`, `Extend(s)`, `HandBack(s)`, `Tick`, `Fail(s)`, `Recover(s)` |
| Properties (`ShardOwnerProps.tla`) | `Safety`, a state predicate; `Liveness`, a temporal formula |
| Your cfg (`ShardOwner.cfg`) | the grader's constants and `TypeOK`; it must pass with every action firing and `ServedAfterFailure` reached, deadlock checking on |

## What the grader checks

1. Every name in the table exists.
2. Your own `ShardOwner.cfg` passes, with every action firing and `ServedAfterFailure` reached.
3. Hidden properties hold on your spec: what the placement service knows about the owner, how a server's copy compares with the service's countdown, what a failure forgets, what extending and handing back do, when the shard may move, and, under your fairness, that the shard is never unserved for good.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a lease that runs out under a failed owner, a server serving after the failure, and a full lease in an owner's hands.
6. Your `Safety` and `Liveness` hold on the reference spec, and between them catch every hand mutant and every systematic mutant that the reference properties catch. A hand mutant that survives is named, with the lesson to revisit.

The hidden-property step checks that your fairness is enough for the second requirement. Nothing checks that it is the weakest that works, or that each conjunct is something operations can deliver. Argue that in `NOTES.md`, one line per fairness conjunct.

Run it from the repository root:

```sh
./tla check --gate 13 --twin
```

Hints: `HINTS.md`, under "13-gate-twin hint 1" to "hint 3". A pass with hint 3 open counts as "passed with help".
