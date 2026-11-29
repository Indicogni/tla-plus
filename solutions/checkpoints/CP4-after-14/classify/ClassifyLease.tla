\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ClassifyLease ----------------------------
(* Evidence for classify item 8, not a lesson model. A lease kept against an
   absolute clock that ticks for ever, so the model is infinite and every
   cfg has to bound it. *)
EXTENDS Naturals

VARIABLES
    now,        \* the absolute time, increased by Tick for ever
    holder,     \* "none" or "client"
    expiry      \* the time the current lease runs out

vars == << now, holder, expiry >>

TypeOK ==
    /\ now \in Nat
    /\ holder \in {"none", "client"}
    /\ expiry \in Nat

Init ==
    /\ now = 0
    /\ holder = "none"
    /\ expiry = 0

Tick ==
    /\ now' = now + 1
    /\ UNCHANGED << holder, expiry >>

\* A lease runs for two ticks.
Grant ==
    /\ holder = "none"
    /\ holder' = "client"
    /\ expiry' = now + 2
    /\ UNCHANGED now

Expire ==
    /\ holder = "client"
    /\ now >= expiry
    /\ holder' = "none"
    /\ UNCHANGED << now, expiry >>

Next == Tick \/ Grant \/ Expire

Spec == Init /\ [][Next]_vars

\* A lease never runs further ahead of the clock than it was granted for.
LeaseBounded == holder = "client" => expiry <= now + 2

\* The two bounds of item 8: on states, and on steps.
NowBound == now <= 4
StepBound == now' <= 4

\* Witness: a lease was granted and has run out.
ExpiredOnce == holder = "none" /\ expiry > 0
=============================================================================
