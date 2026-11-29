---
id: 13-01-ex1
tier: warm-up
minutes: 5
lesson: 13-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 13-01-ex1 · Let the coordinator give up

**Tier:** warm-up. **Time:** about 5 minutes.

This copy of two-phase commit has no crash: the coordinator never fails. It also has no way to abort. `Abort` is a placeholder that never fires.

1. Run `./tla check 13-01-ex1`. The starter reports a deadlock. Read the trace and say, in one sentence, who is waiting for what. Nobody crashed.
2. Fill gap g1 in `TwoPhaseCommit.tla`: until it has decided, the coordinator may give up. It records `"aborted"` and announces the abort to everyone.
3. Run the check again until it passes, with every action firing and every witness reached.

Before you run the check again, decide what your `Abort` must not do. Then break it on purpose: drop one guard, run, and read what TLC says.

The lesson's `specs/TwoPhaseCommit.tla` has an `Abort` of its own; write yours before you open it.

Hints: `HINTS.md`, under "13-01-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/13-distributed-systems/exercises/01-ex1-let-the-coordinator-give-up/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 13-01-ex1` prints "goal met: pass".
