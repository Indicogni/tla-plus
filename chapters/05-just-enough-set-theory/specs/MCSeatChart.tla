\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCSeatChart -----------------------------
(* Counts the charts TypeOK allows, for lesson 05-02. AnyInit starts from
   every function in [Seats -> Guests \cup {Free}] at once, so TLC's distinct
   count is the size of that set. It is a counting device, not a box office:
   every initial state that gives a guest two or three seats breaks
   AtMostOneSeat, which is why its cfg does not check it. *)
EXTENDS SeatChart

AnyInit == seat \in [Seats -> Guests \cup {Free}]

AnySpec == AnyInit /\ [][Next]_vars
=============================================================================
