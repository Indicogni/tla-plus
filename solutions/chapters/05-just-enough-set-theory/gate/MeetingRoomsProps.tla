\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE MeetingRoomsProps --------------------------
(* Your property for the meeting-room gate. The grader checks Safety on the
   reference spec and on every mutant; its hidden checks cover your spec. *)
EXTENDS MeetingRooms

\* >>> GAP g1 (gate): every rule in the README that a single state can break, over cal and held.
Safety ==
    /\ \A r \in Rooms, t \in Slots, p \in People : cal[r, t] = p <=> <<r, t>> \in held[p]
    /\ \A p \in People, t \in Slots : Cardinality({r \in Rooms : cal[r, t] = p}) <= 1
    /\ \A p \in People : Cardinality(held[p]) <= Quota
\* <<< GAP g1
=============================================================================
