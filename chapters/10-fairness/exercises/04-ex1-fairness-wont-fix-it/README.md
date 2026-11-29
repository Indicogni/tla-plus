---
id: 10-04-ex1
tier: warm-up
minutes: 5
lesson: 10-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-04-ex1 · Fairness won't fix it

**Tier:** warm-up. **Time:** about 5 minutes.

A teammate's dining philosophers. Two neighbours sometimes end up eating with the same fork, and the teammate's answer was `SFEverywhereSpec`: strong fairness on every action. The cfg checks `EatersHoldForks` under that spec.

1. Run `./tla check 10-04-ex1`. Read the trace. Which step puts a fork in a second philosopher's hand?
2. Before you change anything, write down why the strong fairness did not stop that step. Lesson 10-04 has the answer in one sentence.
3. Fill gap g1 in `SharedForks.tla`: a philosopher may take its second fork only when that fork is on the table.
4. Run the check again. It must pass, with every action firing and the witness `EatsWhileNeighbourWaits` reached.

Leave the `SPECIFICATION` and `INVARIANT` lines of the cfg as they are. The point is that the fix lives in the action, and that the teammate's fairness, however strong, could not have done its job.

Hints: `HINTS.md`, under "10-04-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/10-fairness/exercises/04-ex1-fairness-wont-fix-it/`; open it after you have a passing answer of your own.

Done when: `./tla check 10-04-ex1` prints "goal met: pass".
