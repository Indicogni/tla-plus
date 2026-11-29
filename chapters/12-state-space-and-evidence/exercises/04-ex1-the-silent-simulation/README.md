---
id: 12-04-ex1
tier: warm-up
minutes: 5
lesson: 12-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-04-ex1 · The silent simulation

**Tier:** warm-up. **Time:** about 5 minutes.

`RecantingCommit.tla` has the bug from 12-04: a participant may give up after voting yes. The cfg runs simulation, as many random behaviors and as long as its `@simulate: depth=40 num=1000` line says, from a fixed seed, in a model where `Participants` has ten members. It finds nothing, and `Commit` never fires.

1. Run `./tla check 12-04-ex1` and read the coverage gap.
2. Fill gap g1 in `RecantingCommit.cfg`: choose the participants so that random behaviors meet the bug. Keep `@simulate` as it is.
3. Run again and read the trace. How many participants voted before the commit?

Write in `NOTES.md` why fewer participants made the bug easier for simulation to find, when more participants give it more ways to happen.

Hints: `HINTS.md`, under "12-04-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/12-state-space-and-evidence/exercises/04-ex1-the-silent-simulation/`.

Done when: `./tla check 12-04-ex1` prints "goal met: violation Consistent".
