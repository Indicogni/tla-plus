---
id: 07-04-ex1
tier: warm-up
minutes: 5
lesson: 07-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07-04-ex1 · Break it with a label

**Tier:** warm-up. **Time:** about 5 minutes.

A parking office has one space left (`Spaces = 1`) and two clerks. In `ParkingPermits.tla`, a clerk checks the register, records the issue, and hands a permit over the counter, all in one step. TLC finds nothing wrong, and the model claims something the office's software does not do: there, the check and the record are separate.

Break it on purpose, as in 03-03: make TLC show you the double issue.

1. Run `./tla check 07-04-ex1`. It passes.
2. Fill gap g1: add one label, named `Issue`, so that two clerks can both hand out a permit for the last space. Delete the `\* GAP` marker. Change nothing outside the gap.
3. Run the check and read the trace: at which step did the second clerk decide, and what did it see?

Before you run it, predict where the label must go. There is a place for one more label that does not break anything; if you find it first, TLC will tell you.

Hints: `HINTS.md`, under "07-04-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/07-pluscal/exercises/04-ex1-break-it-with-a-label/`; open it after you have a passing answer of your own.

Done when: `./tla check 07-04-ex1` prints "goal met: violation NoOverIssue".
