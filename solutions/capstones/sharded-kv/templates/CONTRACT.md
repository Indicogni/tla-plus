<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Contract: the sharded store (reference, after the handoff)

This is `impl/agent-handoff/GIVEN-CONTRACT.md` with the gaps the agent used closed. The changes are listed at the end.

## What the service does

Each key lives on one node, its owner. A controller keeps the shard map and moves keys between nodes. A client may send a put or a get to any node. The node that serves the key answers; every other node refuses, reads included. A move must not lose or invent a value, and a client must never get an answer about a key from a node the shard map does not name at that moment, so never from two nodes at once.

## Files and owners

| File | What it is | Who may change it |
|---|---|---|
| `spec/ShardedKV.tla` | the spec: every behavior the service may have | the owner of the service |
| `spec/ShardedKVProps.tla` | the owner's properties and the mapping onto `GateRef.tla` | the owner of the service |
| `spec/MCShardedKVTrace.tla` and its cfgs | the acceptance test | the owner of the service |
| `CONTRACT.md` | this file | the owner of the service |
| `impl/*.py` | an implementation | the implementer, human or agent |

A pull request that changes a file in the first four rows is a change to the contract, and needs the owner's review on its own. An implementer who changes any of those files to make acceptance pass has failed the task.

## Interface

| Request or event | Carried out when (in `ShardedKV.tla`) | Effect |
|---|---|---|
| put on node `n` | `Put(c, n)`: `k \in serving[n]` | `n`'s copy takes the value; the client gets `ok` |
| get on node `n` | `Get(c, n)`: `k \in serving[n]` | the client gets `n`'s copy |
| move `k` to `dst` | `BeginMove(k, dst)`: `k \in serving[owner[k]]` and `dst # owner[k]` | the owner stops serving `k` before the copy leaves; the map names `dst`; the copy carries the next config version |
| a copy arrives | `Install(m)`: `m.ver > installed[m.to][m.key]` | the destination takes the value, records the version, and serves the key |

A request that is not carried out is refused and changes nothing. **No node answers a get for a key it does not serve, even from a copy it believes is current.** The reason: in this protocol the new owner takes writes as soon as the copy lands, so the old owner's copy can be stale from that moment, and a notice sent after landing (such as a `landed` message) always arrives too late. Closing that window would need the new owner to wait for the old one, which is a different spec.

The guards in this table are the formulas in `ShardedKV.tla`, except `BeginMove`'s `version < MaxMoves`, which bounds the model only (see "Model bounds are not product limits"). Apart from that conjunct, where a comment and a formula disagree, the formula is the contract.

## Properties

`ShardedKVProps.tla` states what the owner requires, independent of how the actions are written:

- `Safety`: a node serves a key only if the shard map names it; while a copy is in flight, nobody serves the key, the copy is headed for the owner, and it carries the sender's current value.
- `Liveness`: every request is answered; a key nobody serves is served again.
- `Ref`: to a client, the store is the atomic map in `GateRef.tla`.

## Logging plan

One JSON line per event, in the format of `BRIEF.md`, written at the moment the implementation decides: `ask` (by the scheduler), `put`, `get`, `move`, `install`. Refused requests and ignored copies are logged too, with `"ok": false`.

**An implementation may not add a message, a timer or a state that changes which node answers for a key without a line in this plan.** If it needs one, that is a change to the contract and to the spec first.

## Acceptance

Your project's CI runs these, with networking disabled:

1. `./tla check capstones/sharded-kv/spec`: every cfg meets its goal.
2. `./tla validate --log <f>` reports "trace accepted" for every committed log of the implementation.
3. `./tla validate <impl> --seed k` reports "trace accepted" for every seed in 1 to 400. The set must include at least one run in which an old copy reaches a node that has given the key away, one in which an old copy reaches the key's owner while a newer copy is on its way there, and one in which a key moves while a client is waiting on it. For the committed scheduler, seed 313 has the first two (implementation A ignores both copies), and seed 12 has the first. The range reaches 400 because, for A, 313 is the only seed in it with the second kind.
4. The implementer pastes no verdict into a message. The reviewer re-runs the commands and reads the raw log.

The course has validated only the committed logs; running seeds 1 to 400 is the implementer's job. An acceptance covers the runs that were logged, and nothing else.

## Model bounds are not product limits

The cfgs check two keys, two nodes, one client, values 1 and 2 and at most three moves (four in the trace replays). These bound what TLC explores. They are not requirements: the service must move keys whenever the operator asks, as often as it asks, between any number of nodes. An implementation that enforces a model bound has changed the product.

## Out of scope

Replication inside a shard, crashes, client caches and routing, the controller's own fault tolerance, and how long a key may be unavailable during a move.

## Where I expected an implementer to drift (written before the handoff)

1. Reads during a move: "refuses" might be read as "refuses writes", because a frozen copy looks safe to read. Trace validation would see it, at the first read from a node that does not serve the key.
2. The model's bounds: if the contract lists `MaxMoves` without saying what it means, it could become a product limit. Trace validation would not see it: a move that never happens writes no line.
3. Acceptance: "the committed logs" lets one lucky run stand for the code.

## Changes after the handoff

1. Reads: "every other node refuses, reads included", with the reason. The agent read "refuses" as "refuses writes" and served reads from the old owner.
2. Logging: no unlogged message may change who answers. The agent's `landed` notice did exactly that, and was invisible to the replay.
3. Bounds: a section saying that `MaxMoves` and the other constants are not limits. The agent hard-coded `MAX_MOVES = 3`.
4. Acceptance: a seed range, and the kinds of run it must include, instead of "the committed logs"; and verdicts are re-run, not pasted. One accepted log was the agent's whole evidence, and a seed inside the range it said it ran is rejected.
5. Interface: the guards are written out, and the owner stops serving before the copy leaves.
6. Files and owners: changing the spec or the acceptance test to pass is a failed task, not a fix.
