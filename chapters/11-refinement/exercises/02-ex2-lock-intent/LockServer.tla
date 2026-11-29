\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE LockServer ------------------------------
(* A lock server and its clients, talking by messages. A client asks for the
   lock, the server grants it to one client at a time and records the owner,
   the client uses the lock and sends a release, and the server clears the
   owner. It abstracts away timeouts, leases, crashes and message loss. *)

CONSTANTS
    Clients,    \* the clients; the cfgs use two model values, so they can compete
    None        \* a model value: "nobody"

VARIABLES
    owner,  \* the client the server has granted the lock to, or None
    pc,     \* each client's phase: "idle", "waiting" or "holding"
    net     \* messages in flight, as a set; a receiver removes what it takes

vars == << owner, pc, net >>

Messages ==
    [type : {"req", "grant", "rel"}, from : Clients]

TypeOK ==
    /\ owner \in Clients \cup {None}
    /\ pc \in [Clients -> {"idle", "waiting", "holding"}]
    /\ net \subseteq Messages

Init ==
    /\ owner = None
    /\ pc = [c \in Clients |-> "idle"]
    /\ net = {}

Request(c) ==
    /\ pc[c] = "idle"
    /\ pc' = [pc EXCEPT ![c] = "waiting"]
    /\ net' = net \cup {[type |-> "req", from |-> c]}
    /\ UNCHANGED owner

\* The server grants a waiting request when nobody owns the lock.
Grant ==
    \E m \in net :
        /\ m.type = "req"
        /\ owner = None
        /\ owner' = m.from
        /\ net' = (net \ {m}) \cup {[type |-> "grant", from |-> m.from]}
        /\ UNCHANGED pc

GetGrant ==
    \E m \in net :
        /\ m.type = "grant"
        /\ pc' = [pc EXCEPT ![m.from] = "holding"]
        /\ net' = net \ {m}
        /\ UNCHANGED owner

Release(c) ==
    /\ pc[c] = "holding"
    /\ pc' = [pc EXCEPT ![c] = "idle"]
    /\ net' = net \cup {[type |-> "rel", from |-> c]}
    /\ UNCHANGED owner

\* The server clears the owner when the owner's release arrives.
GetRelease ==
    \E m \in net :
        /\ m.type = "rel"
        /\ owner = m.from
        /\ owner' = None
        /\ net' = net \ {m}
        /\ UNCHANGED pc

Next ==
    \/ \E c \in Clients : Request(c)
    \/ Grant
    \/ GetGrant
    \/ \E c \in Clients : Release(c)
    \/ GetRelease

Spec == Init /\ [][Next]_vars

\* Witness: a client holds the lock.
SomeoneHolds == \E c \in Clients : pc[c] = "holding"
=============================================================================
