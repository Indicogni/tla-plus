<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Memo: what the model of the sharded store bought us (reference)

To the teammate who asked why we spent two days on a model of a protocol that is "three lines of code".

## The claim

TLC found no violation of `TypeOK`, `Safety`, the refinement onto the atomic map, or `Liveness`, in the model with two keys, two nodes, one client, values 1 and 2 and at most three moves, in which every action fired and both witnesses were reached: a written value carried to a new owner and served there, and a key served again by a node that once sent it away. (The atomic map's own liveness is checked too, but under our mapping it is the same formula as "every request is answered", so it is not separate evidence.) That is a statement about that model. It is not a statement about three nodes, about crashes, or about our code. The reference's state counts are in `generated/facts.json`, under `solutions/capstones/sharded-kv/spec/`; `./tla check capstones/sharded-kv/spec` prints the counts for your own spec.

## The two implementations

| Log | Verdict | First divergence | What went wrong, in the code |
|---|---|---|---|
| `shardkv_a-seed12` | accepted | none | nothing seen; it ignores an old copy of `k1` at `n1`, the node that gave `k1` away |
| `shardkv_a-seed13` | accepted | none | nothing seen |
| `shardkv_a-seed313` | accepted | none | nothing seen; it ignores an old copy at a node that gave the key away, and later one that reaches the key's owner while a newer copy is still on its way there |
| `shardkv_b-seed12` | rejected | entry 19 | an old copy of `k1` (version 2) arrives at `n1`, which gave `k1` away to version 3; B installs it because `n1` is not serving `k1` |
| `shardkv_b-seed13` | accepted | none | the bug is there; this run never delivers an old copy to a node that gave the key away |

Same seed, same first 18 entries, same message at entry 19: A ignores it, B installs it. From then on two nodes answer for `k1`. No client can tell yet, because the old copy holds the current value. A few entries later the client writes 1 to `n2`; then it reads `k1` from `n1` and gets 2, and reads it from `n2` and gets 1. The replay rejected the log at the step where the cause happened, well before any client saw a wrong answer (read the log from entry 19 on to see it). B's own docstring says why it was written that way: a node that already serves a key "already has the newest data for that key", and "Any other copy is new." The second sentence is the bug.

B passes seed 13. A test suite that happened to run seed 13 would have shipped it.

## The agent handoff

| Log | Verdict | First divergence |
|---|---|---|
| `shardkv_agent-seed126` | rejected | entry 10 |
| `shardkv_agent-seed24` | accepted | none |

- **What the spec caught:** at entry 10, `n2` answers a get for `k1`, which had moved to `n1` and landed there shortly before. The answer, 0, is still right, so the rejection looks pedantic. It is not: the agent's old owner keeps answering until a `landed` notice reaches it, and nothing bounds how long that takes. Later in the same log the client writes 2 to `n1`, then reads `k1` from `n2` and gets 0: its own acknowledged write is gone. The spec rejected the run at the first read from the wrong node, before the stale read.
- **What it could not catch, and why:** the agent hard-coded `MAX_MOVES = 3` because the contract's model used `MaxMoves = 3`. A move the controller refuses writes no log line, and the spec never obliges the controller to move, so no log of this code can show the bound: seed 24's moves stop at version 3, and neither the replay nor TLC can tell whether the operator asked for a fourth. The code says it would have been refused. The `landed` notice is the second blind spot: it is unlogged, so the replay cannot see the window it controls; we see only its effect on reads.
- **What I would tighten in the contract** (applied in `CONTRACT.md`): say that non-serving nodes refuse reads too, and why; forbid unlogged messages that change who answers; state that model bounds are not product limits; make acceptance a range of seeds that must include old copies arriving where they can do harm, re-run by the reviewer, not "the committed logs".
- **Which claims in the agent's message hold:** "install only if `ver > installed[key]`" holds. "Reads stay correct" does not hold (seed 126). "Conforms to the spec and the contract" rests on one accepted run, and another run of the same code is rejected. "Never leaves the envelope the model checked" is true and is the problem: the envelope was the model's, not the product's.
- **For each claim of "tested", what was actually checked:** "Ran the scheduler on seeds 1 to 20 with no exceptions" says the code did not crash. It says nothing about the spec, and that range already holds a counterexample: `./tla validate capstones/sharded-kv/impl/agent-handoff/shardkv_agent.py --seed 3` rejects the run at entry 17, where `n2` answers 0 for `k2` after the client's write of 2 to `n1` was acknowledged (the solution cfg `MCShardedKVTrace.agent3.cfg` pins it). "Validated seed 24" holds: re-running that command prints the line the message quotes. I re-ran it and read the `raw log:` line rather than trusting the pasted output; a pasted verdict is a claim, not evidence.
- **My predictions versus the actual drift:** I predicted the read drift and the bound drift (`CONTRACT.md`, "Where I expected an implementer to drift"). I did not predict the unlogged `landed` notice: my logging plan said what to log, not what must not happen without a log line. That is change 2 in the contract.

## What is not verified

Three or more nodes; more than one client; more than three moves in the model (four in the replays); crashes, controller failover, and the stop and acknowledgement messages; how long a key is unavailable. For the code: only the runs that were logged.

## Carrying it over

In my own system, a lease hands ownership of a job from one worker to the next. `Safety`'s "nobody else speaks while ownership is in transit" clause carries over as "no worker acts on a job whose lease is being handed over", and the contract change I would carry over is the logging rule: no unlogged message may change who acts.
