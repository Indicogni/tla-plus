\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE LeaseLock ------------------------------
(* Lease-based lock.

   A client acquires the lock for LeaseTime ticks. lease[c] is the tick at
   which c's lease runs out; a lease is live while lease[c] > clock. A client
   may release early. Time is a bounded counter, so no wall clock is needed. *)
EXTENDS Naturals

CONSTANTS
    Clients,        \* client identifiers
    LeaseTime,      \* ticks a lease lasts
    MaxClock        \* last tick, for model checking

VARIABLES clock, lease

vars == << clock, lease >>

Live(c) == lease[c] > clock

TypeOK ==
    /\ clock \in 0..MaxClock
    /\ lease \in [Clients -> 0..(MaxClock + LeaseTime)]

Init ==
    /\ clock = 0
    /\ lease = [c \in Clients |-> 0]

\* A client takes a fresh lease when no client holds a live one.
\* Fixed in review: the AI's guard looked only at c's own lease.
Acquire(c) ==
    /\ \A d \in Clients : ~Live(d)
    /\ lease' = [lease EXCEPT ![c] = clock + LeaseTime]
    /\ UNCHANGED clock

\* The holder gives the lease back early.
Release(c) ==
    /\ Live(c)
    /\ lease' = [lease EXCEPT ![c] = clock]
    /\ UNCHANGED clock

\* Time passes.
Tick ==
    /\ clock < MaxClock
    /\ clock' = clock + 1
    /\ UNCHANGED lease

Next ==
    \/ \E c \in Clients : Acquire(c)
    \/ \E c \in Clients : Release(c)
    \/ Tick

Spec == Init /\ [][Next]_vars

\* Safety: at most one client holds a live lease.
MutualExclusion == \A c, d \in Clients : Live(c) /\ Live(d) => c = d

\* Witness: one client's lease has ended and another client holds the lock.
HandedOver == \E c, d \in Clients : lease[c] > 0 /\ ~Live(c) /\ Live(d)
=============================================================================
