\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE ParcelLockerProps --------------------------
(* Your property for the parcel locker twin. The grader checks Safety on
   your spec, on the reference spec, and on every mutant. *)
EXTENDS ParcelLocker

\* >>> GAP g1 (twin): the owner's three rules as one state predicate. The assistant's version is below.
Safety ==
    /\ \A p \in Parcels : delivered[p] <= 1
    /\ \A p \in cancelled : delivered[p] = 0
    /\ \A p, q \in Parcels : p # q => claimed[p] \cap claimed[q] = {}
\* <<< GAP g1
=============================================================================
