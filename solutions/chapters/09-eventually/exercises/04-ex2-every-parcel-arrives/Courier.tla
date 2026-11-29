\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE Courier ------------------------------
(* A courier loads parcels from the depot into a van, one at a time, and
   delivers them, one at a time, in any order. When every parcel has been
   delivered the round is over. It abstracts away addresses, routes,
   signatures and time. *)
EXTENDS Naturals

CONSTANT Parcels    \* the cfg uses {"p1", "p2"}: with two parcels, one can
                    \* be delivered while the other is still at the depot

VARIABLE at     \* at[p] is "depot", "van" or "delivered"

vars == << at >>

TypeOK == at \in [Parcels -> {"depot", "van", "delivered"}]

Init == at = [p \in Parcels |-> "depot"]

Load(p) ==
    /\ at[p] = "depot"
    /\ at' = [at EXCEPT ![p] = "van"]

Deliver(p) ==
    /\ at[p] = "van"
    /\ at' = [at EXCEPT ![p] = "delivered"]

\* The round is over and the courier rests.
Finished ==
    /\ \A p \in Parcels : at[p] = "delivered"
    /\ UNCHANGED vars

Next ==
    \/ \E p \in Parcels : Load(p)
    \/ \E p \in Parcels : Deliver(p)
    \/ Finished

\* >>> GAP g1 (core): the courier's behaviors, plus the assumption the depot manager makes about a courier who still has work to do.
Spec == Init /\ [][Next]_vars /\ WF_vars(Next)
\* <<< GAP g1

\* >>> GAP g2 (core): every parcel is delivered, sooner or later.
EveryParcelDelivered == \A p \in Parcels : <>(at[p] = "delivered")
\* <<< GAP g2

\* Witness: one parcel delivered while the other is still at the depot.
OneDoneOneWaiting == \E p, q \in Parcels : at[p] = "delivered" /\ at[q] = "depot"
=============================================================================
