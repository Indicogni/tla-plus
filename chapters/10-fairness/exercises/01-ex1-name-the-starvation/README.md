---
id: 10-01-ex1
tier: warm-up
minutes: 5
lesson: 10-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-01-ex1 · Name the starvation

**Tier:** warm-up. **Time:** about 5 minutes.

`FairLock.tla` is the lock from lesson 10-01, with one line missing: the requirement. `FairLock.cfg` checks it against `WFNextSpec`, the spec in which the system as a whole may never stop.

1. Run `./tla check 10-01-ex1`. All four cfgs pass, because `NoStarvation` is `TRUE`. A requirement that is `TRUE` cannot be broken, so the pass tells you nothing.
2. Fill gap g1: every process that waits eventually gets the lock. Use `~>`, read "leads to", and say it for every process.
3. Run the check again. `FairLock.cfg` must now fail with a lasso. Read it from the bottom: who moves inside the loop, and who never does?

The check also runs `FairLock.grader.cfg`, the course's test of your claim. It uses strong fairness, under which every waiting process really does get in, and in which a process may stay idle for ever. Your `NoStarvation` must pass there. If it fails, your claim demands more than the requirement does, for example that idle processes ask for the lock. It also runs `MCFairLock.cfg`, where only process `A` can starve, and `MCFairLock.mirror.cfg`, where only `B` can: your claim must fail under both, so a claim about one process alone is caught. Leave these files, and `MCFairLock.tla`, as they are.

Hints: `HINTS.md`, under "10-01-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/10-fairness/exercises/01-ex1-name-the-starvation/`; open it after you have a passing answer of your own.

The goals differ: "goal met: property NoStarvation" for `FairLock.cfg` and both `MCFairLock` cfgs, and "goal met: pass" for `FairLock.grader.cfg`.

Done when: `./tla check 10-01-ex1` prints "4 of 4 checks met their expected outcome".
