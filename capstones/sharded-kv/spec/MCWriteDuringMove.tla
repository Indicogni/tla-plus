\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCWriteDuringMove --------------------------
(* A design a teammate proposed, run against your Safety. It is supplied:
   leave it as it is.

   The proposal: "A move is a write outage. Let the old owner keep taking
   puts for a key while its copy of that key is still on the wire; the copy
   is about to land anyway." The store is your ShardedKV with one action
   added, LatePut. Everything else is your Init and your actions.

   The owner's first sentence says this design is wrong, so your Safety must
   say so too: MCWriteDuringMove.cfg's goal is a violation. If your Safety
   holds here, find the state in which a client would call it a bug, and say
   what your Safety does not yet say about it. *)
EXTENDS Naturals

CONSTANTS Keys, Nodes, Vals, Clients, MaxMoves, None    \* as in ShardedKV

VARIABLES owner, version, data, serving, installed, net, pending, reply

vars == << owner, version, data, serving, installed, net, pending, reply >>

\* ShardedKVProps EXTENDS ShardedKV, so one instance holds your actions and
\* your properties, evaluated over this module's variables.
KV == INSTANCE ShardedKVProps

\* The added action: node n takes c's put for a key that n is moving out,
\* while n's copy of the key has not landed yet.
LatePut(c, n) ==
    /\ pending[c] # None
    /\ pending[c].op = "put"
    /\ \E m \in net : /\ m.from = n
                      /\ m.key = pending[c].key
                      /\ m.ver > installed[m.to][m.key]
    /\ data' = [data EXCEPT ![n][pending[c].key] = pending[c].val]
    /\ reply' = [reply EXCEPT ![c] = pending[c]]
    /\ pending' = [pending EXCEPT ![c] = None]
    /\ UNCHANGED << owner, version, serving, installed, net >>

Next ==
    \/ \E c \in Clients, r \in KV!Requests : KV!Ask(c, r)
    \/ \E c \in Clients, n \in Nodes : KV!Put(c, n)
    \/ \E c \in Clients, n \in Nodes : LatePut(c, n)
    \/ \E c \in Clients, n \in Nodes : KV!Get(c, n)
    \/ \E k \in Keys, n \in Nodes : KV!BeginMove(k, n)
    \/ \E m \in KV!Transfers : KV!Install(m)

Spec == KV!Init /\ [][Next]_vars

\* Your Safety, on the proposed design.
ProposalSafety == KV!Safety
=============================================================================
