---
id: 11-04-ex2
tier: core
minutes: 8
lesson: 11-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-04-ex2 · Move a key

**Tier:** core. **Time:** about 8 minutes.

`ShardMoveKV.tla` keeps a store on two shards. `owner[k]` says which shard owns key `k`; each shard has a map over all keys, but only the owner's entry counts. Every key starts on shard A. You write three things: the move, the mapping to `AtomicKV`, and a witness.

1. Run `./tla check 11-04-ex2`. Both cfgs report `WriteVisible` violated after one write. That is the course's check of your mapping: a write must show in the store a client reads, and the starter's `Store` is a constant.
2. Fill gap g2: `Store`, the map a client reads, with each key's value taken from the shard that owns it.
3. Fill gap g1: `Migrate(k)` hands key `k` from shard A to shard B. A client reading the store must see no change, so in the abstract view this step must be a stutter.
4. Fill gap g3: `MovedWithValue`, a state in which a key that has moved to shard B holds a written value there.
5. Run the check until both cfgs pass. Your `ShardMoveKV.cfg` checks the whole spec with your witness. The course's `MCShardMoveKV.cfg` lets clients write only to keys on shard A, so its witness `CarriedOver`, a value on shard B, is reached only by a move that carries the value. Leave `MCShardMoveKV.tla`, its cfg and `WriteVisible` as they are.
6. Then break it on purpose: move the ownership but not the value. Read the trace as in the lesson. Write the shadow of the last two states next to each other: which `AtomicKV` step would you need, and why is there none?

Hints: `HINTS.md`, under "11-04-ex2 hint 1" to "hint 3". The solution is in `solutions/chapters/11-refinement/exercises/04-ex2-move-a-key/`; open it after you have a passing answer of your own.

Both cfgs must meet their goal, "goal met: pass". If TLC finds no violation but an action never fires or a witness is not reached, `./tla` prints "goal not met" and exits with code 1.

Done when: `./tla check 11-04-ex2` prints "goal met: pass".
