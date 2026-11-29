---
id: 13-mx
tier: mixed
minutes: 15
lesson: 13-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-mx · Lease starvation

**Tier:** mixed. **Time:** about 15 minutes. Off the core clock: this is on the mastery path.

A lock server leases one lock to two clients, one at a time. Every clock keeps perfect time, and nothing in `FairLease.tla` can go wrong for safety. The complaint from production is different: "client `c2` has not held the lock since Tuesday."

1. Run `./tla check 13-mx`. Both cfgs report that `EveryClientGetsATurn` is violated. Read the lasso in the `FairLease.cfg` block and say what the scheduler did forever, and why `WF_vars(Next)` let it.
2. Fill gap g1 in `FairLease.tla`: the weakest fairness you can defend under which every client keeps getting a turn. You may not force a holder to release early: real clients release when they are done, or never.
3. Run the check until both cfgs pass with `AboutToExpire` reached.

`FairLease.grader.cfg` is the course's check of your `Fairness`. It runs the same server with `Releasers = {}`: clients that never hand the lock back early. A fairness that gets turns going only by forcing a release has nothing to force there, and fails. Leave it as it is. Two things it cannot see, so check them yourself against the rule above: a conjunct on `Release`, which never fires there, and strong fairness where weak fairness would do.

For each conjunct of your `Fairness`, write one line in `NOTES.md`, under 13-04: what real mechanism makes that assumption true. A server that grants "to whoever asks first" does not make it true. What would?

Hints: `HINTS.md`, under "13-mx hint 1" to "hint 3". The solution is in `solutions/chapters/13-distributed-systems/exercises/mx-lease-starvation/`; open it after you have a passing answer of your own.

Both cfgs must meet their goal, "goal met: pass". If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 13-mx` prints "goal met: pass".
