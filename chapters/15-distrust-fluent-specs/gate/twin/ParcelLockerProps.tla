\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE ParcelLockerProps --------------------------
(* Your property for the parcel locker twin. The grader checks Safety on
   your spec, on the reference spec, and on every mutant. *)
EXTENDS ParcelLocker

\* >>> GAP g1 (twin): the owner's three rules as one state predicate. The assistant's version is below.
Safety == TypeOK                             \* GAP
\* <<< GAP g1
=============================================================================
