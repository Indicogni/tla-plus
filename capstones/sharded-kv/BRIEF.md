<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Brief: the sharded store

## The system

A key-value store keeps each key on one node, the key's *owner*. A controller holds the shard map, which says which node owns which key, and from time to time moves a key to another node to even out the load. A client may send a put or a get to any node. A node answers only for the keys it serves; it refuses the rest, a refusal changes nothing, and the client tries a node again later.

A move of key `k` to node `dst` goes like this.

- The controller starts a move only when `k`'s owner is serving `k`, which is how it knows that the previous move of `k`, if there was one, has landed. It never moves a key to the node that already owns it.
- In one step, the owner stops serving `k`, the shard map names `dst`, the controller's config version goes up by one, and a copy of the owner's value for `k` leaves for `dst`, stamped with the new version. (In the real system the controller tells the owner; the model folds that message into the step.)
- When a copy arrives, the destination installs it: it takes the value, remembers the version, and starts serving the key. Unless the copy is no newer than the last copy of that key it installed. Then it ignores the copy, and ignoring changes nothing.

The network delivers copies late, in any order, and more than once: a copy that has landed can arrive again at any later moment. It never loses a copy for good, because the sender resends until the destination acknowledges. The acknowledgement is not in the model.

Every key starts at 0 on every node. Which node starts with which key is left open. Left out on purpose: replication inside a shard, crashes, client caches and routing, and the controller's own fault tolerance. `MaxMoves` bounds the moves in one run of the model. It is a bound on what TLC explores, not a limit on the product.

## What the owner wants

The owner gave you three sentences. Turning them into formulas is the job.

1. **One key, one voice, and no value lost in transit.** A client never gets an answer about a key from a node the shard map does not name, so never from two nodes. And a move neither loses nor invents a value: what arrives is what the key held when it left. Write it as `Safety`, a state predicate.
2. **Nobody waits forever.** Every request is answered sooner or later, and a key that nobody serves is served again. Write it as `Liveness`, under the fairness your `Spec` states. For each fairness condition, say in a comment which real mechanism justifies it.
3. **To a client, it is one map.** Seen through your mapping, every step of the sharded store is a step of the atomic store in `GateRef.tla` or changes nothing that store can see. Write the mapping as `Ref`.

And one for you: argue a symmetry. If swapping node names, or key names, maps behaviors to behaviors, say why in `DECISIONS.md` and define `Symmetry`.

## Required interface

| Item | Value |
|---|---|
| Module | `ShardedKV` (in `spec/ShardedKV.tla`) |
| CONSTANTS | `Keys` (the grader uses `{k1, k2}`), `Nodes` (`{n1, n2}`), `Vals` (`{1, 2}`), `Clients` (`{c1}`), `MaxMoves` (`3`), `None` (a model value) |
| Supplied | `Requests`, `Transfers`, `vars`, `Next` |
| You write | `TypeOK`, `Init`, `Ask(c, r)`, `Put(c, n)`, `Get(c, n)`, `BeginMove(k, dst)`, `Install(m)`, `Spec`, and the witnesses `CarriedAcross` and `CameBack` |
| Properties (`spec/ShardedKVProps.tla`) | `Safety`, a state predicate; `Liveness`; `Ref == INSTANCE GateRef WITH store <- …` (`pending` and `reply` keep their names); `Symmetry` |
| Cfgs you fill in | `ShardedKV.cfg` (`TypeOK`), `ShardedKVProps.cfg` (`Safety`; `FollowsAtomicKV` is supplied), `ShardedKVProps.live.cfg` (`Liveness`; `AtomicLiveness` is supplied), `ShardedKVProps.symmetry.cfg` (`Safety` under `Symmetry`) |
| Cfgs supplied | `MCWriteDuringMove.cfg`, `MCNoResend.cfg` and `MCLazyMove.cfg` (your properties against three proposals; see below), `MCShardedKVTrace.cfg` and `MCShardedKVTrace.a12.cfg` (replays of two logs of implementation A) |

The hidden checks read your variables with these meanings, so keep them:

| Variable | Meaning |
|---|---|
| `owner[k]` | the node the shard map names for `k`; it changes when a move starts |
| `version` | how many moves the controller has started |
| `data[n][k]` | node `n`'s copy of `k`, stale where `n` does not serve `k` |
| `serving[n]` | the keys node `n` answers for |
| `installed[n][k]` | the version of the last copy of `k` that `n` installed, 0 if none |
| `net` | every copy ever sent, as a record in `Transfers`; a copy is never removed |
| `pending[c]` | client `c`'s unanswered request, a record in `Requests`, or `None` |
| `reply[c]` | `c`'s last answered request, with the value it saw for a get, or `None` |

The witnesses, in words. `CarriedAcross`: a value a client wrote has moved to a new owner, which serves it. `CameBack`: a key is served by a node that once sent it away. A witness the store can reach without doing its job tells you nothing about the job: ask whether a store that carried only the starting 0 across, and let the client write afterwards, would reach yours.

## The implementations and their log

`impl/shardkv_a.py` and `impl/shardkv_b.py` come from two teams; `impl/agent-handoff/shardkv_agent.py` from a coding agent. `impl/sim.py` drives any of them with a seeded scheduler that delivers messages late and twice. Each run prints one JSON line per event, at the moment the implementation decides:

| Event | Line |
|---|---|
| a client asks | `{"op":"ask","c":"c1","r":{"op":"put","key":"k1","val":2}}` |
| a node answers or refuses a put | `{"op":"put","c":"c1","n":"n1","k":"k1","v":2,"ok":true}` |
| a node answers or refuses a get | `{"op":"get","c":"c1","n":"n2","k":"k1","v":2,"ok":true}`; no `v` when refused |
| the controller starts a move | `{"op":"move","k":"k1","from":"n1","to":"n2","v":2,"ver":1}` |
| a copy arrives, installed or ignored | `{"op":"install","k":"k1","from":"n1","to":"n2","v":2,"ver":1,"ok":false}` |

`spec/MCShardedKVTrace.tla` replays a log against your spec: every line must be a step of your `ShardedKV`, or a refusal or ignored copy for which your action is disabled, and your `Safety` must hold throughout. The replay checks `ENABLED`, so a refusal is no step at all, not a branch of `Put` that changes nothing. It is supplied and part of the acceptance test. Two cfgs run it: on seed 313, where A ignores an old copy at the key's owner while a newer copy is on its way there, and on seed 12, which carries written values across moves (every copy in seed 313 carries 0).

## The three proposals

Three teammates have ideas, and each idea is a supplied module that keeps your `Init` and your actions:

- `MCWriteDuringMove.tla`: the old owner keeps taking puts for a key while its copy of the key is still on the wire, so that a move is not a write outage. Your `Safety` must be violated.
- `MCNoResend.tla`: each copy is sent once and never resent, because the network is reliable. Your `Liveness` must be violated.
- `MCLazyMove.tla`: the new owner pulls a copy only when a client asks for the key, so every request is still answered. Your `Liveness` must be violated.

They are there so that a `Safety` or a `Liveness` that says too little shows up on your own machine, before any grader. A property that rejects all three can still say too little elsewhere; the hidden checks below look further.

## What the grader checks

`./tla check --capstone sharded-kv` runs these steps; `./tla progress` records the result. The cfgs in `spec/` let you run your own cfg, the refinement, the replays of A's logs and part of the mutant step yourself, faster.

1. Every name in the interface table exists.
2. Your own `ShardedKV.cfg` passes, with every action firing and both witnesses reached, and every other cfg in `spec/` that has a goal meets it.
3. Hidden invariants and temporal properties hold on your spec: about who serves a key, about copies in flight, about versions, about answers and landings, and the course's own mapping onto `GateRef`.
4. Every action fires under the hidden checks.
5. Hidden witnesses are reached: a write carried across a move; a node that gave a key away while a copy of that key addressed to it is still in the network and can arrive again; a client waiting on a moving key; and a read that sees the written value a move carried.
6. Your `Safety` and `Liveness` hold on the reference spec and are violated by every hand mutant, and by every systematic mutant the reference properties catch. A hand mutant that survives is named, with the lesson to revisit.
7. Your spec implements `Ref!Spec` and `Ref!Liveness`. Because `pending` keeps its name in the mapping, `Ref!Liveness` is the same formula as "every request is answered", the first half of your `Liveness`; it adds no check of the mapping. The refinement's real content is `Ref!Spec`, a safety property.
8. `MCShardedKVTrace.cfg` and `MCShardedKVTrace.a12.cfg` accept implementation A's committed logs (seeds 313 and 12) against your spec.
   Beyond those, the grader replays the other committed logs of A, B and the agent: your TraceSpec must give each the verdict the reference gives it. A disagreement names the log and your verdict, never the reference's.

The grader does not run your symmetry cfg on the mutants, so it cannot tell a sound `Symmetry` from one that hides a bug. That argument is yours. Nor does it read your contract or your memo: `RUBRIC.md` does.
