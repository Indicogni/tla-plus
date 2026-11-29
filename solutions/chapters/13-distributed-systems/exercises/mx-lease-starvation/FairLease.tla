\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE FairLease -----------------------------
(* A lock server leases a lock to one client at a time for Duration ticks.
   Here every clock keeps perfect time, so the lease is one counter. The
   question is not safety but turns: does every client that wants the lock
   keep getting it? It abstracts away drift, messages, and what clients do
   with the lock; every client always wants it. *)
EXTENDS Naturals

CONSTANTS
    Clients,    \* the cfgs use {c1, c2}: two clients are enough for one to starve
    Duration,   \* the cfgs use 2 ticks: a lease lasts long enough to be renewed
                \* by nobody and expire on its own
    Releasers   \* the clients that ever hand the lock back early. FairLease.cfg
                \* uses every client; the grader uses none, since a real client
                \* may hold on until its lease runs out

None == "none"

VARIABLES
    holder,     \* the client holding the lease, or None
    left        \* ticks left on the lease; 0 means the lock is free

vars == << holder, left >>

TypeOK ==
    /\ holder \in Clients \cup {None}
    /\ left \in 0..Duration

Init ==
    /\ holder = None
    /\ left = 0

Acquire(c) ==
    /\ left = 0
    /\ holder' = c
    /\ left' = Duration

Tick ==
    /\ left > 0
    /\ left' = left - 1
    /\ UNCHANGED holder

Release(c) ==
    /\ c \in Releasers
    /\ holder = c
    /\ left > 0
    /\ holder' = None
    /\ left' = 0

Next ==
    \/ \E c \in Clients : Acquire(c)
    \/ Tick
    \/ \E c \in Clients : Release(c)

Spec == Init /\ [][Next]_vars

\* >>> GAP g1 (mixed): the weakest fairness under which every client keeps getting a turn. Do not force anyone to release early.
Fairness ==
    /\ WF_vars(Tick)
    /\ \A c \in Clients : SF_vars(Acquire(c))
\* <<< GAP g1

FairSpec == Spec /\ Fairness

\* Safety, for completeness: the lock is held exactly while time is left on it.
HeldWhileLeased == (left > 0) => holder # None

\* Liveness: every client holds the lock again and again.
EveryClientGetsATurn == \A c \in Clients : []<>(holder = c /\ left > 0)

\* Witness: a lease that has run part of its course, so time really passes
\* while somebody holds the lock.
AboutToExpire == holder # None /\ left = 1
=============================================================================
