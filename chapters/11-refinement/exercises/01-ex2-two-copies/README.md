---
id: 11-01-ex2
tier: core
minutes: 8
lesson: 11-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-01-ex2 · Two copies

**Tier:** core. **Time:** about 8 minutes.

Build the middle granularity of the store: a primary and a backup, with no messages and no client. `TwoCopyKV.tla` names the variables, the three actions and a witness; the three action bodies are placeholders.

1. Run `./tla check 11-01-ex2`. Two cfgs report a deadlock in the initial state; `MCTwoCopyKV.shape.cfg` reports that the initial state violates `ShapeEnabled`, because no write can fire. Why does a spec whose every action is `FALSE` deadlock at once?
2. Fill gaps g1 to g3. In `Write(k, v)`, the primary sets key `k` to `v` and the backup does not change. In `Copy`, when the two maps differ, the backup becomes a copy of the primary's whole map. In `BackupCrash`, a backup that holds something restarts empty.
3. Run the check until all three cfgs pass with every action firing and `BackupFull` reached.
4. Compare the two distinct counts. `TwoCopyKV.cfg` has the crash; `MCTwoCopyKV.cfg` runs the same model without it. The lesson's "TLC is lying to you" card says they are equal. Before you open its fold, write down which states a crash reaches and how a run with no crash reaches each of them.

Leave the three `MCTwoCopyKV` files as they are. `MCTwoCopyKV.shape.cfg` is the course's check that each of your actions changes exactly what step 2 says, and can fire whenever step 2 says it may. <!-- lint-allow: number reason=a step number of this README's list, not a count -->

Hints: `HINTS.md`, under "11-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/11-refinement/exercises/01-ex2-two-copies/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.
All three cfgs must meet their goal, "goal met: pass". You are done when every cfg prints its "goal met" line and none prints "goal not met" or "starter state". The run's last line, "3 of 3 checks met their expected outcome", is no sign of that: the untouched starter prints it too.

Done when: `./tla check 11-01-ex2` prints "goal met: pass".
