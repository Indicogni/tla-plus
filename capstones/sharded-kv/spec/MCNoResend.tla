\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCNoResend -----------------------------
(* A second proposal, run against your Liveness. It is supplied: leave it as
   it is.

   The proposal: "Resending copies until the destination acknowledges is a
   lot of machinery. Our network is reliable; send each copy once." The
   store is your Init and your actions, unchanged. What changes is the
   fairness: clients keep retrying (weak fairness, one condition per
   client), and nothing promises that a copy in flight ever lands.

   The owner's second sentence says this design is wrong, so your Liveness
   must say so too: MCNoResend.cfg's goal is a violation of it. Whether weak
   fairness for clients is enough in your own Spec is a separate question,
   and yours to argue. *)
EXTENDS Naturals

CONSTANTS Keys, Nodes, Vals, Clients, MaxMoves, None    \* as in ShardedKV

VARIABLES owner, version, data, serving, installed, net, pending, reply

vars == << owner, version, data, serving, installed, net, pending, reply >>

\* ShardedKVProps EXTENDS ShardedKV, so one instance holds your actions and
\* your properties, evaluated over this module's variables.
KV == INSTANCE ShardedKVProps

Spec ==
    /\ KV!Init
    /\ [][KV!Next]_vars
    /\ \A c \in Clients : WF_vars(\E n \in Nodes : KV!Put(c, n) \/ KV!Get(c, n))

\* Your Liveness, on the proposed design.
ProposalLiveness == KV!Liveness
=============================================================================
