\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCEarlyWrite ----------------------------
(* Solution-only. Backs a sentence in templates/PROPERTIES.md: a design in
   which the new owner takes puts before its copy lands passes Safety and
   fails only the refinement. The store is the spec next to it with one
   action added, EarlyPut. *)
EXTENDS Naturals

CONSTANTS Keys, Nodes, Vals, Clients, MaxMoves, None

VARIABLES owner, version, data, serving, installed, net, pending, reply

vars == << owner, version, data, serving, installed, net, pending, reply >>

KV == INSTANCE ShardedKVProps

\* Node n is the key's owner on the map and takes c's put, although its copy
\* has not landed and it does not serve the key yet.
EarlyPut(c, n) ==
    /\ pending[c] # None
    /\ pending[c].op = "put"
    /\ n = owner[pending[c].key]
    /\ pending[c].key \notin serving[n]
    /\ data' = [data EXCEPT ![n][pending[c].key] = pending[c].val]
    /\ reply' = [reply EXCEPT ![c] = pending[c]]
    /\ pending' = [pending EXCEPT ![c] = None]
    /\ UNCHANGED << owner, version, serving, installed, net >>

Next ==
    \/ \E c \in Clients, r \in KV!Requests : KV!Ask(c, r)
    \/ \E c \in Clients, n \in Nodes : KV!Put(c, n)
    \/ \E c \in Clients, n \in Nodes : EarlyPut(c, n)
    \/ \E c \in Clients, n \in Nodes : KV!Get(c, n)
    \/ \E k \in Keys, n \in Nodes : KV!BeginMove(k, n)
    \/ \E m \in KV!Transfers : KV!Install(m)

Spec == KV!Init /\ [][Next]_vars

EarlySafety == KV!Safety

\* The refinement onto GateRef, written out here with the reference mapping
\* (KV!Truth): checked through the instance, TLC reports the violated action
\* property by its place in GateRef, and the engine cannot name it.
Store == [k \in Keys |-> KV!Truth(k)]

AtomicStep ==
    \/ \E c \in Clients, r \in KV!Requests :
          /\ pending[c] = None
          /\ pending' = [pending EXCEPT ![c] = r]
          /\ Store' = Store
          /\ reply' = reply
    \/ \E c \in Clients :
          /\ pending[c] # None
          /\ pending' = [pending EXCEPT ![c] = None]
          /\ IF pending[c].op = "put"
             THEN /\ Store' = [Store EXCEPT ![pending[c].key] = pending[c].val]
                  /\ reply' = [reply EXCEPT ![c] = pending[c]]
             ELSE /\ Store' = Store
                  /\ reply' = [reply EXCEPT ![c] = [pending[c] EXCEPT !.val = Store[pending[c].key]]]

EarlyRefines == [][AtomicStep]_<< Store, pending, reply >>
=============================================================================
