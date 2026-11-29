\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE GateRef --------------------------------
(* AtomicKV, the one-line intent from lesson 11-02, with its clients put back
   in. A client asks for one operation; the store does it all at once and
   answers. There are no servers, no shards and no moves: one map, one step
   per operation. The capstone's ShardedKV must implement this module, and
   the grader looks for it under the name GateRef. This file is supplied: do
   not change it.

   Why the clients are here: the AtomicKV of 11-02 has only `store`, and in
   it any key may change to any value at any moment. A write that is lost,
   so that a key goes back to an older value, is a legal step there. With
   the clients in the module, the store may change only when a client's
   write is done, and a read must answer what the store holds. *)

CONSTANTS
    Keys,     \* the keys; the grader uses two model values
    Vals,     \* the values a client may write; every key starts at 0
    Clients,  \* the clients; the grader uses one
    None      \* a model value: "no request" and "no answer yet"

\* A put names a key and a value. A get names a key; its val is 0 until the
\* store fills in the answer.
Requests == [op : {"put"}, key : Keys, val : Vals] \cup [op : {"get"}, key : Keys, val : {0}]

VARIABLES
    store,    \* the map: every key's current value
    pending,  \* each client's request that has not been answered, or None
    reply     \* each client's last answered request, with the value it saw, or None

vars == << store, pending, reply >>

Init ==
    /\ store = [k \in Keys |-> 0]
    /\ pending = [c \in Clients |-> None]
    /\ reply = [c \in Clients |-> None]

Ask(c, r) ==
    /\ pending[c] = None
    /\ pending' = [pending EXCEPT ![c] = r]
    /\ UNCHANGED << store, reply >>

\* The whole operation in one step: a put changes one key and echoes the
\* request; a get changes nothing and answers the key's value.
Do(c) ==
    /\ pending[c] # None
    /\ LET r == pending[c] IN
         IF r.op = "put"
         THEN /\ store' = [store EXCEPT ![r.key] = r.val]
              /\ reply' = [reply EXCEPT ![c] = r]
         ELSE /\ reply' = [reply EXCEPT ![c] = [r EXCEPT !.val = store[r.key]]]
              /\ UNCHANGED store
    /\ pending' = [pending EXCEPT ![c] = None]

Next ==
    \/ \E c \in Clients, r \in Requests : Ask(c, r)
    \/ \E c \in Clients : Do(c)

Spec == Init /\ [][Next]_vars

\* The promise to clients: every request is answered sooner or later.
Liveness == \A c \in Clients : (pending[c] # None) ~> (pending[c] = None)
=============================================================================
