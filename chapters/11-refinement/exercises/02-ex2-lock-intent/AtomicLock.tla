\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE AtomicLock ------------------------------
(* The intent of a lock: at most one client holds it, and taking or giving it
   back happens all at once. It abstracts away messages, the server, and the
   gap between being granted the lock and knowing it. *)

CONSTANTS
    Clients,    \* the clients; the cfgs use two model values
    None        \* a model value: "nobody"

VARIABLE holder     \* the client that holds the lock, or None

vars == << holder >>

TypeOK == holder \in Clients \cup {None}

\* >>> GAP g1 (core): nobody holds the lock.
Init == holder \in Clients                   \* GAP
\* <<< GAP g1

\* >>> GAP g2 (core): a client takes the lock, which must be free.
Acquire(c) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g2

\* >>> GAP g3 (core): the client holding the lock gives it back.
Release(c) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g3

Next ==
    \/ \E c \in Clients : Acquire(c)
    \/ \E c \in Clients : Release(c)

Spec == Init /\ [][Next]_vars

\* Witness: somebody holds the lock.
Held == holder # None

\* The course's check that your intent is tight enough: the lock never passes
\* straight from one client to another without being free in between.
NoSteal == [][holder = None \/ holder' = None \/ holder' = holder]_vars

\* The course's check of your Init: nobody holds the lock at the start. As a
\* PROPERTY, a formula with no prime and no temporal operator is checked on
\* the initial states only.
StartsFree == holder = None
=============================================================================
