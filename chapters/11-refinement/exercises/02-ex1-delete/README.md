---
id: 11-02-ex1
tier: warm-up
minutes: 5
lesson: 11-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-02-ex1 · Delete

**Tier:** warm-up. **Time:** about 5 minutes.

Product adds a delete to the store. The intent changes first; the design comes later.

1. Run `./tla check 11-02-ex1`. `AtomicKV.cfg` reports that `DeleteAvailable` is violated after one write: a key holds a value, and the starter's `Delete` cannot remove it. `MCReplicatedKV.cfg` is the refinement check from the lesson, against this new intent; leave its result for step 4. <!-- lint-allow: number reason=a step number of this list, not a count -->
2. Fill gap g1 in `AtomicKV.tla`: `Delete(k)` returns key `k` to `NoVal`, if it holds a value. No other key changes.
3. Run the check. `AtomicKV.cfg` checks three course properties at the bottom of `AtomicKV.tla`: no step changes more than one key (`OneKeyPerStep`), a delete takes its key back to `NoVal` and does nothing else (`DeleteClears`), and a key that holds a value can always be deleted (`DeleteAvailable`). Leave them and the cfg as they are.
4. Before you read the second result, predict: `ReplicatedKV` has no delete. Does it still implement the intent that has one?

Hints: `HINTS.md`, under "11-02-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/11-refinement/exercises/02-ex1-delete/`; open it after you have a passing answer of your own.

Both cfgs must meet their goal, "goal met: pass", with every action firing and the witness reached. If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 11-02-ex1` prints "goal met: pass".
