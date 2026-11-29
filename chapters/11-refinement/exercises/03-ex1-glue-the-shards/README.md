---
id: 11-03-ex1
tier: warm-up
minutes: 5
lesson: 11-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-03-ex1 · Glue the shards

**Tier:** warm-up. **Time:** about 5 minutes.

`ShardedKV.tla` splits the store across two shard servers. Shard A's map `a` covers only the keys in `KeysA`; shard B's map `b` covers only `KeysB`. Neither is the store. Together they should be.

1. Run `./tla check 11-03-ex1`. TLC reports that the very first state is not an initial state of `AtomicKV`. The starter mapping reads the whole store off shard A. Why is that wrong before any step happens?
2. Fill gap g1 in `MCShardedKV.tla`: one map over all of `Keys`, each key's value taken from the shard that owns it. `Keys` is defined in `ShardedKV` as `KeysA \cup KeysB`.
3. Run the check until it passes with the shadow witness `ShadowFull` reached.

Hints: `HINTS.md`, under "11-03-ex1 hint 1" to "hint 3". The solution is in `solutions/chapters/11-refinement/exercises/03-ex1-glue-the-shards/`; open it after you have a passing answer of your own.

If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 11-03-ex1` prints "goal met: pass".
