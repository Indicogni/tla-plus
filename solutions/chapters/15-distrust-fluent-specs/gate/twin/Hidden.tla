\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for the gate 15 twin (parcel locker). The engine copies
   this file to GateHidden.tla and checks it against the learner's spec. *)
EXTENDS ParcelLocker, FiniteSets

\* @lesson 15-02
DeliveredAtMostOnce == \A p \in Parcels : delivered[p] <= 1

\* @lesson 15-02
OneClaimer == \A p \in Parcels : Cardinality(claimed[p]) <= 1

\* @lesson 15-02
OneParcelPerCourier == \A k \in Couriers : Cardinality({p \in Parcels : k \in claimed[p]}) <= 1

\* @lesson 15-04
CancelMeansUntouched == \A p \in cancelled : delivered[p] = 0 /\ claimed[p] = {}

\* @lesson 15-03
DeliveredMeansUnclaimed == \A p \in Parcels : delivered[p] > 0 => claimed[p] = {}

\* @lesson 15-03
DeliveredSeen == \E p \in Parcels : delivered[p] = 1

\* @lesson 15-01
CancelledSeen == cancelled # {}

\* @lesson 15-01
TwoClaimedAtOnce == \E p, q \in Parcels : p # q /\ claimed[p] # {} /\ claimed[q] # {}
=============================================================================
