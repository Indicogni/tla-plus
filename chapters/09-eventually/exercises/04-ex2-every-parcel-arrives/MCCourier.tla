\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCCourier -----------------------------
(* The course's own checks of EveryParcelDelivered, on two couriers.

   The first is the same courier with no assumption at all: Init and Next,
   nothing more. That courier may stop for good with parcels in the van,
   so a property that says every parcel arrives must fail here.

   The second never stops while it has work, but it is careless: it loads
   every parcel, delivers one, and then never delivers again. Its spec
   lets it rest there, with the rest in the van, so TLC reports no
   deadlock and the trace ends in a stutter. One parcel arrives and the
   others never do, so a
   property that says every parcel arrives must fail here too. It fails
   only if it is about each parcel, and about delivery, not loading.

   Leave this file as it is. *)
EXTENDS Courier

NoAssumptionSpec == Init /\ [][Next]_vars

\* Delivers a parcel only while nothing has been delivered yet.
DeliverOnlyOne(p) ==
    /\ Deliver(p)
    /\ \A q \in Parcels : at[q] # "delivered"

\* Every parcel has left the depot and one has been delivered: the careless
\* courier may rest here, with the rest in the van. Nothing changes.
RestWithParcel ==
    /\ \A p \in Parcels : at[p] # "depot"
    /\ \E p \in Parcels : at[p] = "van"
    /\ \E p \in Parcels : at[p] = "delivered"
    /\ UNCHANGED vars

CarelessNext ==
    \/ \E p \in Parcels : Load(p)
    \/ \E p \in Parcels : DeliverOnlyOne(p)
    \/ RestWithParcel

CarelessSpec == Init /\ [][CarelessNext]_vars /\ WF_vars(CarelessNext)
=============================================================================
