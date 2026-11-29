---
id: 14-01-ex1
tier: warm-up
minutes: 5
lesson: 14-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 14-01-ex1 · Explain the recovery

**Tier:** warm-up. **Time:** about 5 minutes.

`kv.py` logs `{"op":"recover"}` when the server answers again after a crash. The starter `KVStore.tla` in this folder has no recovery at all: `Recover == FALSE`. The seed 1 log has two recoveries.

1. Run `./tla check 14-01-ex1`. Before you do, write down the record at which you expect the replay of seed 1 to stop, and why that one.
2. Fill gap g1 in `KVStore.tla`: the step that explains a recovery. Ask what a recovery needs, what it changes, and what it must leave alone.
3. Run the check again.

The check also runs `KVTrace.grader.cfg`, the course's test of your `Recover`, on the seed 3 log, in which `kv.py` really did lose an acknowledged put. A `Recover` that explains too much (one that may also set the store to whatever the code later reads) would explain that loss too, and the grader would accept a run that broke the contract. There, the replay must be rejected at the read that shows the loss. `KVTrace.crash.cfg` replays a short hand-written log, `kv-unlogged-crash.ndjson`, whose second crash was never logged. A `Recover` that may fire while the server is up, or one that may leave it down, would explain the missing crash away; the replay must be rejected at the second recovery. Leave both files as they are.

If you change only the module and the result does not change, check that you deleted the `\* GAP` marker.

Hints: `HINTS.md`, under "14-01-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/14-specs-meet-code/exercises/01-ex1-explain-the-recovery/`; open it after you have a passing answer of your own.

All three cfgs must meet their goals: "goal met: trace-accepted" for `KVTrace.cfg`, "goal met: trace-rejected at=3" for `KVTrace.crash.cfg`, and "goal met: trace-rejected at=6" for `KVTrace.grader.cfg`. The line below is the one to look for first; you are done when every one of them appears.

Done when: `./tla check 14-01-ex1` prints "goal met: trace-accepted".
