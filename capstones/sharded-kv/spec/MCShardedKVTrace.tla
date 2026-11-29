\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCShardedKVTrace ---------------------------
(* The TraceSpec for the implementations under ../impl/: the behaviors of
   your ShardedKV pinned to one log. It is supplied, and it is part of the
   acceptance test, so do not change it to make a log pass. It names only
   the actions and variables of the required interface, so it replays a log
   against whatever ShardedKV is next to it: yours.

   Every matcher uses one of your actions, or checks that none of them was
   enabled; none restates a guard. A request a node carried out ("ok": true)
   must be a step of your spec with the values the log reports. A request it
   refused, or a copy it ignored ("ok": false), must be one your spec could
   not have carried out, and changes nothing. The cfgs also check your Safety
   in every state of the replay.

   Which node starts with which key is in no entry the replay reads (the
   log's comment record names it, and the replay skips that record): Init
   leaves the map open, as your spec does, and a wrong guess dies at the
   first entry that contradicts it. *)
EXTENDS Naturals, Sequences, TraceLog

CONSTANTS Keys, Nodes, Vals, Clients, MaxMoves, None    \* as in ShardedKV

VARIABLES owner, version, data, serving, installed, net, pending, reply, l

vars == << owner, version, data, serving, installed, net, pending, reply, l >>

\* ShardedKVProps EXTENDS ShardedKV, so one instance holds your actions and
\* your properties.
KV == INSTANCE ShardedKVProps

\* The next entry. A matcher reads it only after Is has checked l < Len(Trace).
Entry == Trace[l + 1]

Is(op) ==
    /\ l < Len(Trace)
    /\ Entry.op = op

\* The request the entry reports, in the shape of Requests.
Asked == [op |-> Entry.op, key |-> Entry.k, val |-> IF Entry.op = "put" THEN Entry.v ELSE 0]

\* The copy the entry reports, in the shape of Transfers.
Copy == [key |-> Entry.k, from |-> Entry.from, to |-> Entry.to, val |-> Entry.v, ver |-> Entry.ver]

\* A refusal changes nothing. (Written out: on the pinned TLC, UNCHANGED of an
\* instance's vars stops with "the identifier ... is either undefined".)
Unchanged == UNCHANGED << owner, version, data, serving, installed, net, pending, reply >>

Step == l' = l + 1

TypeOK ==
    /\ KV!TypeOK
    /\ l \in 0..Len(Trace)

Init ==
    /\ KV!Init
    /\ l = 0

\* {"op":"ask","c":"c1","r":{"op":"put","key":"k1","val":2}}
MatchAsk ==
    /\ Is("ask")
    /\ Entry.c \in Clients
    /\ Entry.r \in KV!Requests
    /\ KV!Ask(Entry.c, Entry.r)
    /\ Step

\* {"op":"put","c":"c1","n":"n1","k":"k1","v":2,"ok":true}
MatchPut ==
    /\ Is("put")
    /\ Entry.ok
    /\ Entry.n \in Nodes
    /\ pending[Entry.c] = Asked
    /\ KV!Put(Entry.c, Entry.n)
    /\ Step

\* {"op":"get","c":"c1","n":"n2","k":"k1","v":2,"ok":true}: v is the answer.
MatchGet ==
    /\ Is("get")
    /\ Entry.ok
    /\ Entry.n \in Nodes
    /\ pending[Entry.c] = Asked
    /\ KV!Get(Entry.c, Entry.n)
    /\ reply'[Entry.c].val = Entry.v
    /\ Step

\* {"op":"put","c":"c1","n":"n2","k":"k1","v":2,"ok":false}, and the same for
\* a get without its v: the node refused, so your spec must not have let it
\* answer.
Refuse ==
    /\ Is("put") \/ Is("get")
    /\ ~Entry.ok
    /\ Entry.n \in Nodes
    /\ pending[Entry.c] = Asked
    /\ IF Entry.op = "put" THEN ~ENABLED KV!Put(Entry.c, Entry.n)
                           ELSE ~ENABLED KV!Get(Entry.c, Entry.n)
    /\ Unchanged
    /\ Step

\* {"op":"move","k":"k1","from":"n1","to":"n2","v":2,"ver":1}
MatchMove ==
    /\ Is("move")
    /\ Entry.k \in Keys
    /\ Entry.to \in Nodes
    /\ KV!BeginMove(Entry.k, Entry.to)
    /\ net' = net \cup {Copy}
    /\ Step

\* {"op":"install","k":"k1","from":"n1","to":"n2","v":2,"ver":1,"ok":true}
MatchInstall ==
    /\ Is("install")
    /\ Entry.ok
    /\ Copy \in KV!Transfers
    /\ KV!Install(Copy)
    /\ Step

\* The same entry with "ok": false: the destination ignored the copy, so your
\* spec must not have let it install that copy, and the copy must be one
\* that was sent.
Ignore ==
    /\ Is("install")
    /\ ~Entry.ok
    /\ Copy \in net
    /\ ~ENABLED KV!Install(Copy)
    /\ Unchanged
    /\ Step

Next ==
    \/ MatchAsk
    \/ MatchPut
    \/ MatchGet
    \/ Refuse
    \/ MatchMove
    \/ MatchInstall
    \/ Ignore

Spec == Init /\ [][Next]_vars

\* Your Safety, checked in every state of the replay.
ReplaySafety == KV!Safety

\* Acceptance: fails exactly when every entry has been matched.
TraceUnfinished == l < Len(Trace)
=============================================================================
