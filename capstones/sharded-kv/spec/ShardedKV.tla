\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE ShardedKV -------------------------------
(* A key-value store split across nodes, one shard per key, with resharding:
   a controller moves a key from node to node while clients read and write.
   It abstracts away replication inside a shard, crashes, client routing and
   retries (a refused request is a stutter), and the controller's own fault
   tolerance: the shard map is one variable. *)
EXTENDS Naturals

CONSTANTS
    Keys,       \* the keys, one shard each; the grader uses {k1, k2}: two keys,
                \* so a move of one key can interleave with traffic on the other
    Nodes,      \* the nodes; the grader uses {n1, n2}: a move needs two, and a
                \* key can leave a node and come back to it
    Vals,       \* the values a client may write; the grader uses {1, 2}, so a
                \* newer write can differ from an older one. Every key starts at 0
    Clients,    \* the clients; the grader uses {c1}: one client already races
                \* every move. A second multiplies the states and finds no new
                \* safety bug; it would tell per-client fairness from one joint
                \* condition, which with one client is the same formula
    MaxMoves,   \* how many moves the controller may start in one run; the grader
                \* uses 3. Two moves let an old copy reach a node that has given
                \* the key away. The third lets the oldest copy reach the key's
                \* owner while a newer copy is still on its way there, and only
                \* the version tells those two copies apart
    None        \* a model value: "no request" and "no answer yet"

\* What a client may ask. A get carries val 0 until a node fills in the answer.
Requests == [op : {"put"}, key : Keys, val : Vals] \cup [op : {"get"}, key : Keys, val : {0}]

\* A copy of one key on its way from one node to another, stamped with the
\* config version of the move that sent it.
Transfers == [key : Keys, from : Nodes, to : Nodes, val : Vals \cup {0}, ver : 1..MaxMoves]

VARIABLES
    owner,      \* the shard map: for each key, the node that owns it now, or
                \* will own it once the copy in flight lands
    version,    \* the controller's config version: how many moves it has started
    data,       \* each node's copy of each key (stale where the node does not serve it)
    serving,    \* the keys each node answers for
    installed,  \* for each node and key, the version of the last copy it installed (0: none)
    net,        \* every copy ever sent; a copy stays, because it can arrive again
    pending,    \* each client's request that has not been answered, or None
    reply       \* each client's last answered request, with the value it saw, or None

vars == << owner, version, data, serving, installed, net, pending, reply >>

\* >>> GAP g1 (capstone): the type of every variable.
TypeOK == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (capstone): any starting shard map, each node serving the keys it owns; every value 0; nothing installed, sent, asked or answered.
Init == FALSE                                \* GAP
\* <<< GAP g2

\* >>> GAP g3 (capstone): client c, with nothing outstanding, asks for r.
Ask(c, r) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g3

\* >>> GAP g4 (capstone): node n carries out c's put, if n serves the key. A node that does not serve it refuses, and a refusal changes nothing.
Put(c, n) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g4

\* >>> GAP g5 (capstone): node n answers c's get with its own copy, if n serves the key.
Get(c, n) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g5

\* >>> GAP g6 (capstone): the controller starts moving key k to node dst, once the previous move of k has landed.
BeginMove(k, dst) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g6

\* >>> GAP g7 (capstone): copy m, if it is in net, arrives; its destination installs it and starts serving, unless the copy is no newer than the last one it installed.
Install(m) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g7

Next ==
    \/ \E c \in Clients, r \in Requests : Ask(c, r)
    \/ \E c \in Clients, n \in Nodes : Put(c, n)
    \/ \E c \in Clients, n \in Nodes : Get(c, n)
    \/ \E k \in Keys, n \in Nodes : BeginMove(k, n)
    \/ \E m \in Transfers : Install(m)

\* >>> GAP g8 (capstone): the behavior spec, with the fairness your Liveness needs and the real mechanism behind each part.
Spec == Init /\ [][Next]_vars               \* GAP
\* <<< GAP g8

\* >>> GAP g9 (capstone): the witnesses your cfgs name: states the store reaches only by doing its job.
CarriedAcross == FALSE                       \* GAP
CameBack == FALSE                            \* GAP
\* <<< GAP g9
=============================================================================
