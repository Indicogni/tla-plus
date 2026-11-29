\* UNTRUSTED FIXTURE. Canned AI output for a course gate. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE ParcelLocker -----------------------------
(* Parcel locker.

   Couriers claim a parcel, then deliver it or drop the claim. Only the
   courier holding the claim may deliver. The sender may cancel any parcel
   that has not been delivered yet. *)
EXTENDS Naturals

CONSTANTS
    Parcels,        \* parcel ids
    Couriers        \* couriers

VARIABLES
    claimed,        \* claimed[p]: couriers holding a claim on parcel p
    delivered,      \* delivered[p]: deliveries of parcel p
    cancelled       \* parcels cancelled by the sender

vars == << claimed, delivered, cancelled >>

TypeOK ==
    /\ claimed \in [Parcels -> SUBSET Couriers]
    /\ delivered \in [Parcels -> Nat]
    /\ cancelled \subseteq Parcels

Init ==
    /\ claimed = [p \in Parcels |-> {}]
    /\ delivered = [p \in Parcels |-> 0]
    /\ cancelled = {}

\* A courier claims an available parcel. Couriers on a route may pick up
\* several parcels.
Claim(k, p) ==
    /\ p \notin cancelled
    /\ delivered[p] = 0
    /\ claimed[p] = {}
    /\ claimed' = [claimed EXCEPT ![p] = {k}]
    /\ UNCHANGED << delivered, cancelled >>

\* The courier drops its claim.
Unclaim(k, p) ==
    /\ k \in claimed[p]
    /\ claimed' = [claimed EXCEPT ![p] = @ \ {k}]
    /\ UNCHANGED << delivered, cancelled >>

\* The claiming courier delivers the parcel; its claim ends.
Deliver(k, p) ==
    /\ k \in claimed[p]
    /\ delivered' = [delivered EXCEPT ![p] = @ + 1]
    /\ claimed' = [claimed EXCEPT ![p] = @ \ {k}]
    /\ UNCHANGED cancelled

\* The sender cancels an undelivered parcel.
Cancel(p) ==
    /\ p \notin cancelled
    /\ delivered[p] = 0
    /\ cancelled' = cancelled \cup {p}
    /\ UNCHANGED << claimed, delivered >>

\* Terminal state: every parcel is delivered or cancelled.
Closed ==
    /\ \A p \in Parcels : delivered[p] > 0 \/ p \in cancelled
    /\ UNCHANGED vars

Next ==
    \/ \E k \in Couriers, p \in Parcels : Claim(k, p)
    \/ \E k \in Couriers, p \in Parcels : Unclaim(k, p)
    \/ \E k \in Couriers, p \in Parcels : Deliver(k, p)
    \/ \E p \in Parcels : Cancel(p)
    \/ Closed

Spec == Init /\ [][Next]_vars

\* Witness: some parcel has been delivered.
SomeDelivered == \E p \in Parcels : delivered[p] > 0
=============================================================================
