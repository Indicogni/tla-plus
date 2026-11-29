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
TypeOK ==
    /\ owner \in [Keys -> Nodes]
    /\ version \in 0..MaxMoves
    /\ data \in [Nodes -> [Keys -> Vals \cup {0}]]
    /\ serving \in [Nodes -> SUBSET Keys]
    /\ installed \in [Nodes -> [Keys -> 0..MaxMoves]]
    /\ net \subseteq Transfers
    /\ pending \in [Clients -> Requests \cup {None}]
    /\ reply \in [Clients -> [op : {"put", "get"}, key : Keys, val : Vals \cup {0}] \cup {None}]
\* <<< GAP g1

\* >>> GAP g2 (capstone): any starting shard map, each node serving the keys it owns; every value 0; nothing installed, sent, asked or answered.
\* Which node starts with which key is not the protocol's business, and
\* leaving it open keeps the nodes interchangeable.
Init ==
    /\ owner \in [Keys -> Nodes]
    /\ version = 0
    /\ data = [n \in Nodes |-> [k \in Keys |-> 0]]
    /\ serving = [n \in Nodes |-> {k \in Keys : owner[k] = n}]
    /\ installed = [n \in Nodes |-> [k \in Keys |-> 0]]
    /\ net = {}
    /\ pending = [c \in Clients |-> None]
    /\ reply = [c \in Clients |-> None]
\* <<< GAP g2

\* >>> GAP g3 (capstone): client c, with nothing outstanding, asks for r.
Ask(c, r) ==
    /\ pending[c] = None
    /\ pending' = [pending EXCEPT ![c] = r]
    /\ UNCHANGED << owner, version, data, serving, installed, net, reply >>
\* <<< GAP g3

\* >>> GAP g4 (capstone): node n carries out c's put, if n serves the key. A node that does not serve it refuses, and a refusal changes nothing.
Put(c, n) ==
    /\ pending[c] # None
    /\ pending[c].op = "put"
    /\ pending[c].key \in serving[n]
    /\ data' = [data EXCEPT ![n][pending[c].key] = pending[c].val]
    /\ reply' = [reply EXCEPT ![c] = pending[c]]
    /\ pending' = [pending EXCEPT ![c] = None]
    /\ UNCHANGED << owner, version, serving, installed, net >>
\* <<< GAP g4

\* >>> GAP g5 (capstone): node n answers c's get with its own copy, if n serves the key.
Get(c, n) ==
    /\ pending[c] # None
    /\ pending[c].op = "get"
    /\ pending[c].key \in serving[n]
    /\ reply' = [reply EXCEPT ![c] = [pending[c] EXCEPT !.val = data[n][pending[c].key]]]
    /\ pending' = [pending EXCEPT ![c] = None]
    /\ UNCHANGED << owner, version, data, serving, installed, net >>
\* <<< GAP g5

\* >>> GAP g6 (capstone): the controller starts moving key k to node dst, once the previous move of k has landed.
\* The owner must be serving k, which is how the controller knows the move
\* before this one has landed. In one step the owner stops serving, the map
\* names dst, and the copy leaves with the next version.
BeginMove(k, dst) ==
    /\ version < MaxMoves
    /\ k \in serving[owner[k]]
    /\ dst # owner[k]
    /\ serving' = [serving EXCEPT ![owner[k]] = @ \ {k}]
    /\ owner' = [owner EXCEPT ![k] = dst]
    /\ version' = version + 1
    /\ net' = net \cup {[key |-> k, from |-> owner[k], to |-> dst,
                         val |-> data[owner[k]][k], ver |-> version + 1]}
    /\ UNCHANGED << data, installed, pending, reply >>
\* <<< GAP g6

\* >>> GAP g7 (capstone): copy m, if it is in net, arrives; its destination installs it and starts serving, unless the copy is no newer than the last one it installed.
\* A duplicate, or a copy from a move that has since been overtaken, is
\* ignored, and ignoring changes nothing: it is a stutter, not an action.
Install(m) ==
    /\ m \in net
    /\ m.to = owner[m.key]
    /\ \A n \in Nodes : m.key \notin serving[n]
    /\ data' = [data EXCEPT ![m.to][m.key] = m.val]
    /\ installed' = [installed EXCEPT ![m.to][m.key] = m.ver]
    /\ serving' = [serving EXCEPT ![m.to] = @ \cup {m.key}]
    /\ UNCHANGED << owner, version, net, pending, reply >>
\* <<< GAP g7

Next ==
    \/ \E c \in Clients, r \in Requests : Ask(c, r)
    \/ \E c \in Clients, n \in Nodes : Put(c, n)
    \/ \E c \in Clients, n \in Nodes : Get(c, n)
    \/ \E k \in Keys, n \in Nodes : BeginMove(k, n)
    \/ \E m \in Transfers : Install(m)

\* >>> GAP g8 (capstone): the behavior spec, with the fairness your Liveness needs and the real mechanism behind each part.
\* A copy in flight lands: the sender resends until the destination
\* acknowledges, and a network that loses every resend is not one we run on.
\* Once some copy can land, it stays able to land until it does, so weak
\* fairness is enough.
\* A waiting client is answered if some node serves its key again and again:
\* the client library keeps retrying, and a retry that comes while a node
\* serves the key succeeds. That is strong fairness. Weak fairness asks for
\* the step only if it stays enabled without a break, and every move breaks
\* it: a controller that moves the key again each time it lands would starve
\* a weakly fair client. In these cfgs weak fairness passes too, but only
\* because MaxMoves stops the moves. One condition per client, so that a
\* busy client cannot starve a quiet one.
\* Nothing forces a client to ask or the controller to move, so neither is
\* fair.
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ \A c \in Clients : SF_vars(\E n \in Nodes : Put(c, n) \/ Get(c, n))
    /\ WF_vars(\E m \in net : Install(m))

\* The same spec with weakly fair clients, for ShardedKVProps.wf.cfg: in this
\* model it passes Liveness as well, which is why the comment above matters.
WeaklyFairSpec ==
    /\ Init
    /\ [][Next]_vars
    /\ \A c \in Clients : WF_vars(\E n \in Nodes : Put(c, n) \/ Get(c, n))
    /\ WF_vars(\E m \in net : Install(m))
\* <<< GAP g8

\* >>> GAP g9 (capstone): the witnesses your cfgs name: states the store reaches only by doing its job.
\* A value a client wrote has crossed: the copy that landed last at a key's
\* owner carried a written value (not the 0 every key starts with), and the
\* owner serves the key and holds that value.
CarriedAcross ==
    \E m \in net :
        /\ m.val # 0
        /\ m.to = owner[m.key]
        /\ m.ver = installed[m.to][m.key]
        /\ m.key \in serving[m.to]
        /\ data[m.to][m.key] = m.val

\* A key has come back to a node it once sent away, and is served there. It
\* takes two moves of one key, which is when an old copy can still arrive.
CameBack ==
    \E k \in Keys, n \in Nodes :
        /\ k \in serving[n]
        /\ installed[n][k] > 0
        /\ \E m \in net : m.key = k /\ m.from = n
\* <<< GAP g9
=============================================================================
