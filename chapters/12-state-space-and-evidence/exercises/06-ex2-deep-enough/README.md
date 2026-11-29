---
id: 12-06-ex2
tier: core
minutes: 8
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-06-ex2 · Deep enough

**Tier:** core. **Time:** about 8 minutes.

`TicketIds.tla` numbers help desk tickets from a counter that wraps around after `MaxId` numbers. Nothing stops it from handing out a number that is still in use. A teammate checks it the way a bounded tool would: `CONSTRAINT Shallow` stops TLC from exploring past level `Bound`, much as Apalache's `--length` stops at a number of steps. The check passes, and the teammate writes "deep enough for any real bug".

1. Run `./tla check 12-06-ex2`. It passes, every action fires, and two tickets are open at once.
2. Before you change anything, work out on paper how many tickets must be opened, with none closed, before a number is reused.
3. Fill gap g1 in `TicketIds.cfg`: raise `Bound` until the check meets the bug. Predict the smallest value first; `Shallow`'s comment says how TLC counts.
4. Read the trace, and in `NOTES.md` write the smallest `Bound` that meets the bug and why, which row of the evidence table the teammate's run belongs to, and the claim it really supported. The grader accepts any bound that meets the bug; the smallest one is your job.

Do not remove the constraint or fix `Open`. The point is the bound.

Hints: `HINTS.md`, under "12-06-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/12-state-space-and-evidence/exercises/06-ex2-deep-enough/`.

Done when: `./tla check 12-06-ex2` prints "goal met: violation UniqueIds".
