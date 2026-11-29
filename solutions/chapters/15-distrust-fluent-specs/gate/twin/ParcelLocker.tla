\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE ParcelLocker -----------------------------
(* The reference parcel locker for the gate 15 twin. A courier claims a
   parcel before delivering it and carries one parcel at a time; a claim can
   be dropped; the sender can cancel any undelivered parcel, which recalls a
   courier who has claimed it. It abstracts away addresses, routes, and the
   network between couriers and the locker. *)
EXTENDS Naturals

CONSTANTS
    Parcels,        \* parcel ids; the grader uses {p1, p2}
    Couriers        \* couriers; the grader uses {k1, k2}, so two couriers
                    \* can reach for the same parcel, and one courier can
                    \* reach for two

VARIABLES
    claimed,        \* claimed[p]: the couriers who claimed parcel p
    delivered,      \* delivered[p]: how many times parcel p was delivered
    cancelled       \* parcels the sender has cancelled

vars == << claimed, delivered, cancelled >>

TypeOK ==
    /\ claimed \in [Parcels -> SUBSET Couriers]
    /\ delivered \in [Parcels -> Nat]
    /\ cancelled \subseteq Parcels

Init ==
    /\ claimed = [p \in Parcels |-> {}]
    /\ delivered = [p \in Parcels |-> 0]
    /\ cancelled = {}

\* A courier with empty hands claims a parcel that is unclaimed, undelivered
\* and not cancelled.
Claim(k, p) ==
    /\ p \notin cancelled
    /\ delivered[p] = 0
    /\ claimed[p] = {}
    /\ \A q \in Parcels : k \notin claimed[q]
    /\ claimed' = [claimed EXCEPT ![p] = {k}]
    /\ UNCHANGED << delivered, cancelled >>

\* Courier k drops its claim.
Unclaim(k, p) ==
    /\ k \in claimed[p]
    /\ claimed' = [claimed EXCEPT ![p] = @ \ {k}]
    /\ UNCHANGED << delivered, cancelled >>

\* Courier k delivers the parcel it claimed; the claim ends.
Deliver(k, p) ==
    /\ k \in claimed[p]
    /\ delivered' = [delivered EXCEPT ![p] = @ + 1]
    /\ claimed' = [claimed EXCEPT ![p] = @ \ {k}]
    /\ UNCHANGED cancelled

\* The sender cancels an undelivered parcel; a courier holding it is recalled.
Cancel(p) ==
    /\ p \notin cancelled
    /\ delivered[p] = 0
    /\ cancelled' = cancelled \cup {p}
    /\ claimed' = [claimed EXCEPT ![p] = {}]
    /\ UNCHANGED delivered

\* Every parcel is delivered or cancelled: nothing is left to do.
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

\* Witness for your cfg: some parcel has been delivered.
SomeDelivered == \E p \in Parcels : delivered[p] > 0
=============================================================================
