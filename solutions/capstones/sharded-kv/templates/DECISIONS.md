<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions about the sharded-store model (reference)

## Abstractions

| What I left out or simplified | Why | What bug it could hide |
|---|---|---|
| The controller tells the owner to stop serving; the model folds that message into `BeginMove` | One step keeps "the map names `dst`" and "the owner stops serving" together, which is what the real protocol must achieve with a fence | A real owner that keeps serving after the map changed, because the stop message is late. The model cannot show it; the contract has to require the owner to stop before the copy leaves |
| The acknowledgement from destination to controller is not modelled; the controller reads `serving[owner[k]]` | It carries no data, and its only job is to tell the controller the move landed | A controller that starts the next move on a lost or early acknowledgement (the agent's `landed` notice is the same kind of message, sent to the old owner) |
| One shard per key; no replication inside a shard | The protocol under test is the move, not replication | Anything about replicas disagreeing during a move |
| No crashes, no controller failover; the shard map is one variable | The bugs under test, stale and duplicate copies, need no crash to appear; crashes would add recovery, which the brief leaves out | A controller that restarts with an old map and starts a second move of a key that is in flight |
| A refused request is a stutter; client retries and routing are not modelled | Retrying changes nothing until some node serves the key | Retry storms, client caches of the map |
| The network is a set that never forgets a copy (`net`) | Duplicates and arbitrary delay come for free; loss is assumed away by fairness on `Install` | A network that loses every resend |

## Bounds

| Constant | Value in the cfgs | Why it is big enough |
|---|---|---|
| `Keys` | `{k1, k2}` | A move of one key interleaves with traffic on another, and two keys can be in flight at once |
| `Nodes` | `{n1, n2}` | A key can leave a node and come back to it, which is when an old copy can arrive at a node that gave the key away (`CameBack`, `StaleCopyLeft`). A third node adds copies to bystanders, not a new kind of bug I can name |
| `Vals` | `{1, 2}` | A newer write can differ from an older one, so a lost or stale value is visible |
| `Clients` | `{c1}` | One client already races every move; a second multiplies states and adds no safety bug I can name. It would tell per-client fairness from one joint condition (with one client they are the same formula), which is why the fairness argument below is made per client in words |
| `MaxMoves` | `3` (four in the replay cfgs) | Two moves of one key let an old copy reach a node that gave the key away. A third lets the oldest copy reach the key's owner while the newest is still on its way there: the only case in which a dedupe by "owner, and nobody serving" goes wrong (hand mutant M8). With two moves that dedupe passes every check. The replay cfgs need four because the scheduler asks for up to four moves in a run |

## Fairness

| Condition in `Spec` | The real mechanism that justifies it |
|---|---|
| `SF_vars(\E n \in Nodes : Put(c, n) \/ Get(c, n))` for each client | The client library keeps retrying, and a retry that comes while some node serves the key succeeds. That needs the key to be served again and again, not without a break, so it is strong fairness: every move disables the client's step until the copy lands. With this, `Liveness` holds even if the controller moved a key forever, because every move lands. Weak fairness also passes these cfgs (`ShardedKVProps.wf.cfg`); by the argument above, not by any TLC run, it passes only because `MaxMoves` stops the moves. One condition per client, so that one busy client cannot starve another |
| `WF_vars(\E m \in net : Install(m))` | The sender resends a copy until the destination acknowledges, and the network does not lose every resend. Once some copy can land, it stays able to land until one does, so weak fairness is enough |
| none on `Ask` or `BeginMove` | Nothing forces a client to ask or the operator to rebalance |

## Symmetry

`Symmetry == Permutations(Nodes) \cup Permutations(Keys)`. `Init` allows every starting shard map, so it is closed under renaming nodes and renaming keys. No action names a particular node or key, and `Safety` and the witnesses quantify over all of them, so a renaming maps each behavior to a behavior and each violation to a violation. `Vals` are numbers, so they are not permuted, and there is one client. The symmetry cfg checks only invariants: TLC's symmetry reduction can miss liveness violations (lesson 12-03), and `Liveness` and the refinement run in their own cfgs without it. The reduction is the expected size: the symmetry cfg reports roughly a quarter of the distinct states of `ShardedKVProps.cfg` (two node orders times two key orders; not exactly a quarter, because some states are their own mirror image). The counts are in `generated/facts.json` under `solutions/capstones/sharded-kv/spec/`.

## What is not verified

- Anything with three or more nodes, two or more clients, or more than three moves (four in the trace replays).
- Unavailability: how long a key is unserved. With strongly fair clients `Liveness` does not lean on `MaxMoves`, but no cfg checks a model without the bound, so that sentence is an argument, not a TLC result.
- The stop message, the acknowledgement, crashes and controller failover (see the table above).
- The implementations, beyond the committed logs and any seeds you ran: trace validation covers the runs that happened.
- The witnesses `CarriedAcross` and the hidden `ReadSeesCarriedWrite` are state predicates, so they cannot say in which order things happened. `CarriedAcross` needs the landed copy to carry a written value and the owner to hold it; a store that dropped the value on landing could still reach it if the client then wrote the very same value, and such a store fails the refinement anyway.
