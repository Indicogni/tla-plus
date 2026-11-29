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

1. Run `./tla check 11-01-ex2`. Both cfgs report a deadlock in the initial state. Why does a spec whose every action is `FALSE` deadlock at once?
2. Fill gaps g1 to g3. In `Write(k, v)`, the primary sets key `k` to `v` and the backup does not change. In `Copy`, when the two maps differ, the backup becomes a copy of the primary's whole map. In `BackupCrash`, a backup that holds something restarts empty.
3. Run the check until both cfgs pass with every action firing and `BackupFull` reached.
4. Compare the two distinct counts. `TwoCopyKV.cfg` has the crash; `MCTwoCopyKV.cfg` runs the same model without it. The lesson's "TLC is lying to you" card says they are equal. Before you open its fold, write down which states a crash reaches and how a run with no crash reaches each of them.

Leave the two `MCTwoCopyKV` files as they are. The cfgs check the type, coverage and `BackupFull`, not that each action changes only what step 2 says, so compare your actions with step 2 yourself. <!-- lint-allow: number reason=step numbers of this README's list, not counts -->

Hints: `HINTS.md`, under "11-01-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/11-refinement/exercises/01-ex2-two-copies/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 11-01-ex2` prints "goal met: pass".
