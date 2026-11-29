---
id: 06-04-ex1
tier: warm-up
minutes: 5
lesson: 06-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-04-ex1 · Never both inside

**Tier:** warm-up. **Time:** about 5 minutes.

`NaiveMutex.tla` is the lesson's attempt 1, with the requirement left as `TRUE`. Write it.

1. Run `./tla check 06-04-ex1`. Both cfgs pass, and TLC warns about the starter's claim. Read the warning.
2. Fill gap g1: `MutualExclusion` says the two processes are never both inside at once. Use `pc`, and `Other(p)` if you like.
3. Run the check. The goal is the counterexample to the lesson's first attempt.

The check also runs `MCNaiveMutex.cfg`, the course's own test of your claim: a safe mutex built from the same variables, in which a process raises its flag first, goes in only once the other flag is down, and may lower its flag and start again while it waits. That mutex never lets both in, so your `MutualExclusion` must pass there. A claim that fails there forbids something a safe mutex does, such as one process being inside while the other waits with its flag up. Leave the two `MC` files as they are.

Hints: `HINTS.md`, under "06-04-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/06-concurrency-is-interleaving/exercises/04-ex1-never-both-inside/`; open it after you have an answer of your own.

Both cfgs must meet their goals: "goal met: violation MutualExclusion" for `NaiveMutex.cfg`, and "goal met: pass" for `MCNaiveMutex.cfg`.

Done when: `./tla check 06-04-ex1` prints "goal met: violation MutualExclusion".
