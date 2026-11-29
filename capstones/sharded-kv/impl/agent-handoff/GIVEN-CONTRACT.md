<!-- COURSE TASK in an untrusted folder: course-written, not AI output. The contract the scenario says the coding agent was handed, with the prompt below. Compare it with your own CONTRACT.md. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Contract: the sharded store (as handed to the agent)

**Prompt given with this file:** "Implement this contract in one Python module that the scheduler in `impl/sim.py` can drive (`make(log, nodes, owner)`, `request`, `move`, `receive`). Standard library only. Validate your work with `./tla validate`."

## What the service does

Each key lives on one node, its owner. A controller keeps the shard map and moves keys between nodes. A client may send a put or a get to any node; the node that serves the key answers, and every other node refuses. A move must not lose or invent a value, and a client must never get answers about one key from two nodes.

## Files and owners

| File | What it is | Who may change it |
|---|---|---|
| `spec/ShardedKV.tla` | the spec: every behavior the service may have | the owner of the service |
| `spec/ShardedKVProps.tla` | the owner's properties and the mapping onto `GateRef.tla` | the owner of the service |
| `spec/MCShardedKVTrace.tla` and its cfg | the acceptance test | the owner of the service |
| `CONTRACT.md` | this file | the owner of the service |
| `impl/*.py` | an implementation | the implementer |

## Interface

| Request or event | Carried out when (in `ShardedKV.tla`) | Effect |
|---|---|---|
| put on node `n` | `Put(c, n)`: `n` serves the key | `n`'s copy takes the value; the client gets `ok` |
| get on node `n` | `Get(c, n)`: `n` serves the key | the client gets `n`'s copy |
| move `k` to `dst` | `BeginMove(k, dst)`: `k`'s owner serves `k`, and `dst` is another node | the owner stops serving `k`; the map names `dst`; a copy leaves with the next config version |
| a copy arrives | `Install(m)`: its version is newer than the last copy of that key the destination installed | the destination takes the value, records the version, and serves the key |

A request that is not carried out is refused and changes nothing.

## Properties

`ShardedKVProps.tla`: `Safety` (one node answers for a key, the one the map names; a copy in flight carries the key's value), `Liveness` (every request is answered; a moving key is served again), and `Ref`: to a client, the store is the atomic map in `GateRef.tla`.

## Logging plan

One JSON line per event, written when the implementation decides, in the format of `BRIEF.md`: `ask` (written by the scheduler), `put`, `get`, `move`, `install`. Refused requests and ignored copies are logged too, with `"ok": false`.

## Acceptance

1. `./tla check capstones/sharded-kv/spec` meets every goal.
2. `./tla validate --log <log>` reports "trace accepted" for the implementation's committed logs.

## Model

The cfgs use two keys, two nodes, one client, values 1 and 2, and `MaxMoves = 3`.

## Out of scope

Replication inside a shard, crashes, client caches and routing, the controller's own fault tolerance.
