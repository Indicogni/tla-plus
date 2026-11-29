---
id: 10-01-ex2
tier: core
minutes: 8
lesson: 10-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-01-ex2 · Be the scheduler

**Tier:** core. **Time:** about 8 minutes.

In the lab you starved `B` by clicking. Now write your strategy down, so that TLC can check every behavior it allows.

`MCFairLock.tla` extends the lock. `HostileNext` is your strategy: an action that says, in each state, which `FairLock` steps you allow. `HostileSpec` runs it without ever stopping while it allows a step. `MCFairLock.cfg` then checks two properties of every behavior your strategy produces:

- `WFNextSpec`: it is a legal behavior of `FairLock`, even under the rule that the system may never stop while some step is possible;
- `BStarves`: from some point on, `B` waits for ever.

1. Run `./tla check 10-01-ex2`. The starter strategy lets `B` ask and then allows nothing. Read which property fails, and why.
2. Fill gap g1. Your strategy may only allow `FairLock` actions, such as `Request(A)` or `Acquire(A)`, and it must never leave the system with nothing to do while a `FairLock` step is possible. Think about what you allow while `B` is idle, and what you allow once it waits.
3. Run the check. It must pass, with the witness `Contended` reached. Its coverage line counts the top-level disjuncts of your `HostileNext`, not `FairLock`'s actions; `WFNextSpec` is the check that every step you allow is a `FairLock` step.

If `WFNextSpec` fails, read its lasso: in its last state some step was possible, and your strategy allowed none of them. If `BStarves` fails, your strategy let `B` in.

Leave `MCFairLock.cfg`, `HostileSpec` and `BStarves` as they are.

Hints: `HINTS.md`, under "10-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/10-fairness/exercises/01-ex2-be-the-scheduler/`; open it after you have a passing answer of your own.

Done when: `./tla check 10-01-ex2` prints "goal met: pass".
