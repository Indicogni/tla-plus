\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCSeatReserve ----------------------------
(* The course's wrapper for the interleavings lab. It adds nothing to the
   model: it names the bad end of a run so that TLC itself, not the lab,
   decides which leaves of the tree are marked. *)
EXTENDS SeatReserve

\* More seats sold than the plane has: the state NoOverbooking forbids.
Overbooked == sold > Seats

\* What the lab shows for each state: the two variables, plus TLC's own
\* verdict on Overbooked. The lab reads the lab_bad_ field as a mark.
LabView ==
    [sold |-> sold, pc |-> pc, lab_bad_Overbooked |-> Overbooked]
=============================================================================
