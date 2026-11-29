\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCLazyMove -----------------------------
(* A third proposal, run against your Liveness. It is supplied: leave it as
   it is.

   The proposal: "Why push a copy that nobody has asked for? Let the new
   owner pull it the first time a client asks for the key." The store is
   your Init and your actions, except that a copy lands only while a client
   is waiting on its key. Clients keep retrying, and a copy that may land
   does land (weak fairness for both), so every request is answered.

   The owner's second sentence says this design is still wrong: a key that
   nobody asks for is never served again. MCLazyMove.cfg's goal is a
   violation of your Liveness. *)
EXTENDS Naturals

CONSTANTS Keys, Nodes, Vals, Clients, MaxMoves, None    \* as in ShardedKV

VARIABLES owner, version, data, serving, installed, net, pending, reply

vars == << owner, version, data, serving, installed, net, pending, reply >>

\* ShardedKVProps EXTENDS ShardedKV, so one instance holds your actions and
\* your properties, evaluated over this module's variables.
KV == INSTANCE ShardedKVProps

\* Your Install, taken only while some client waits on the copy's key.
PulledInstall(m) ==
    /\ \E c \in Clients : pending[c] # None /\ pending[c].key = m.key
    /\ KV!Install(m)

Next ==
    \/ \E c \in Clients, r \in KV!Requests : KV!Ask(c, r)
    \/ \E c \in Clients, n \in Nodes : KV!Put(c, n)
    \/ \E c \in Clients, n \in Nodes : KV!Get(c, n)
    \/ \E k \in Keys, n \in Nodes : KV!BeginMove(k, n)
    \/ \E m \in KV!Transfers : PulledInstall(m)

Spec ==
    /\ KV!Init
    /\ [][Next]_vars
    /\ \A c \in Clients : WF_vars(\E n \in Nodes : KV!Put(c, n) \/ KV!Get(c, n))
    /\ WF_vars(\E m \in KV!Transfers : PulledInstall(m))

\* Your Liveness, on the proposed design.
ProposalLiveness == KV!Liveness
=============================================================================
