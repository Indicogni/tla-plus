---
id: 12-05-ex1
tier: warm-up
minutes: 5
lesson: 12-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-05-ex1 · The lock that remembers

**Tier:** warm-up. **Time:** about 5 minutes.

`SpinLock.tla` has two workers and one lock word. `MutualExclusion` holds in every reachable state, and `SpinLock.cfg` agrees. `MCSpinLock.cfg` asks the 12-05 question: from every typed state where `Inv` holds, does every step keep it?

1. Run `./tla check 12-05-ex1`. The ordinary check passes. The induction check finds a violation after one step. Read the first state of the trace: is it a state the lock can reach from `Init`?
2. Fill gap g1 in `SpinLock.tla`: add one conjunct to `Inv` that every reachable state satisfies and that state does not.
3. Run again. Both cfgs must pass: the induction check shows `Inv` is inductive, and the ordinary check shows it allows every state the lock really reaches.

Leave `MCSpinLock.tla` and both cfgs as they are.

Hints: `HINTS.md`, under "12-05-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/12-state-space-and-evidence/exercises/05-ex1-the-lock-that-remembers/`.

Both cfgs must meet their goals, `MCSpinLock.cfg` and `SpinLock.cfg`: the line below appears once for each.

Done when: `./tla check 12-05-ex1` prints "goal met: pass".
