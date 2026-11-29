\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCCourier -----------------------------
(* The course's own checks of EveryParcelDelivered, on two couriers.

   The first is the same courier with no assumption at all: Init and Next,
   nothing more. That courier may stop for good with parcels in the van,
   so a property that says every parcel arrives must fail here.

   The second never stops while it has work, but it is careless: it loads
   every parcel, delivers one, and then drives round for ever with the
   rest in the van. One parcel arrives and the others never do, so a
   property that says every parcel arrives must fail here too. It fails
   only if it is about each parcel, and about delivery, not loading.

   Leave this file as it is. *)
EXTENDS Courier

NoAssumptionSpec == Init /\ [][Next]_vars

\* Delivers a parcel only while nothing has been delivered yet.
DeliverOnlyOne(p) ==
    /\ Deliver(p)
    /\ \A q \in Parcels : at[q] # "delivered"

\* Every parcel has left the depot, one has been delivered, and the courier
\* drives round with the rest. Nothing changes.
DriveRound ==
    /\ \A p \in Parcels : at[p] # "depot"
    /\ \E p \in Parcels : at[p] = "van"
    /\ \E p \in Parcels : at[p] = "delivered"
    /\ UNCHANGED vars

CarelessNext ==
    \/ \E p \in Parcels : Load(p)
    \/ \E p \in Parcels : DeliverOnlyOne(p)
    \/ DriveRound

CarelessSpec == Init /\ [][CarelessNext]_vars /\ WF_vars(CarelessNext)
=============================================================================
