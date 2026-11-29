\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE LeaseKVEdgeRenew ------------------------------
(* LeaseKV with one change, marked below: the holder may renew in the very
   tick its lease runs out, "so that a renewal racing the expiry wins".

   The rest of this comment is LeaseKV's.

   One register guarded by a time-limited lease: the contract's Spec.tla for
   lessons 14-05 and 14-06. A client acquires the lease, writes the register
   while it holds the lease, renews it, and releases it. Time is a counter
   that the environment ticks, so "expired" means now >= expires; no wall
   clock appears. It abstracts away the network, client caches and how the
   server stores the register. *)
EXTENDS Naturals

CONSTANTS
    Clients,    \* who may ask for the lease; the cfgs use {"c1", "c2"}, as sim.py does
    Dur,        \* ticks a lease lasts; the cfgs use 3, so a lease can be renewed
                \* before it runs out and also run out unrenewed
    MaxTime,    \* the last tick in the model: 5 is enough for an expiry, a renewal
                \* and a second holder; the TraceSpec uses 12 to cover sim.py's runs
    Vals        \* values a write may store; the cfgs use {1, 2}. The register starts at 0.

Nobody == "nobody"

VARIABLES
    now,        \* the current tick
    holder,     \* the client holding the lease, or Nobody
    expires,    \* the tick at which the current lease runs out
    granted,    \* the tick at which the current lease was acquired
    val         \* the register

vars == << now, holder, expires, granted, val >>

TypeOK ==
    /\ now \in 0..MaxTime
    /\ holder \in Clients \cup {Nobody}
    /\ expires \in 0..(MaxTime + Dur)
    /\ granted \in 0..MaxTime
    /\ val \in Vals \cup {0}

\* c holds a lease that has not run out.
Valid(c) == holder = c /\ now < expires

\* Nobody holds a lease that has not run out.
Free == holder = Nobody \/ now >= expires

Init ==
    /\ now = 0
    /\ holder = Nobody
    /\ expires = 0
    /\ granted = 0
    /\ val = 0

\* Any client may take a lease that is free.
Acquire(c) ==
    /\ Free
    /\ holder' = c
    /\ expires' = now + Dur
    /\ granted' = now
    /\ UNCHANGED << now, val >>

\* While its lease is valid, the holder may extend it to Dur ticks from now.
Renew(c) ==
    /\ holder = c /\ now <= expires            \* CHANGED: was Valid(c)
    /\ expires' = now + Dur
    /\ UNCHANGED << now, holder, granted, val >>

\* The holder writes the register.
Write(c, v) ==
    /\ Valid(c)
    /\ val' = v
    /\ UNCHANGED << now, holder, expires, granted >>

\* The holder gives the lease back early.
Release(c) ==
    /\ Valid(c)
    /\ holder' = Nobody
    /\ UNCHANGED << now, expires, granted, val >>

\* The environment: time passes.
Tick ==
    /\ now < MaxTime
    /\ now' = now + 1
    /\ UNCHANGED << holder, expires, granted, val >>

Next ==
    \/ \E c \in Clients : Acquire(c)
    \/ \E c \in Clients : Renew(c)
    \/ \E c \in Clients, v \in Vals : Write(c, v)
    \/ \E c \in Clients : Release(c)
    \/ Tick

Spec == Init /\ [][Next]_vars

\* Witnesses. A renewed lease needs an acquire, time passing and a renewal.
\* A lapsed writer needs an acquire, a write, and enough ticks for the lease
\* to run out with nobody taking it.
Renewed == holder # Nobody /\ expires > granted + Dur
LapsedWriter == holder # Nobody /\ now >= expires /\ val # 0
=============================================================================
