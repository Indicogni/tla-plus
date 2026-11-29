---
id: 12-02-ex2
tier: core
minutes: 8
lesson: 12-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-02-ex2 · What the view forgets

**Tier:** core. **Time:** about 8 minutes.

`ReviewedBoard.tla` is the task board with a reviewer, who may send a finished task back at most `MaxReopens` times. Two counters ride along: `reopens`, one per task, and `clock`, a step count for the dashboard. A teammate's `CONSTRAINT ClockCap` stops the check after one step.

1. Run `./tla check 12-02-ex2` and read the coverage gap.
2. Fill gap g1 in `ReviewedBoard.tla`: `BoardView`, the tuple of variables TLC should compare. A variable may go only if nothing can tell two states apart by it: no guard, no update of another variable, no property.
3. Fill gap g1 in `ReviewedBoard.cfg`: replace the cap with `VIEW BoardView`.
4. Run again. Then try the view without `reopens` in a copy of the folder, and predict first what `./tla` will say about the witness `SentBackToTheLimit`.

The witness is the course's check of your view: it needs the reviewer to send one task back as often as the rule allows, which a view that forgets the wrong counter cannot reach.

Hints: `HINTS.md`, under "12-02-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/12-state-space-and-evidence/exercises/02-ex2-what-the-view-forgets/`.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 12-02-ex2` prints "goal met: pass".
