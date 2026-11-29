\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE BareClock -------------------------------
(* HourClock with the subscript taken off the box: Spec says []Next where
   HourClock says [][Next]_vars. Everything else is the same. *)
EXTENDS Naturals

VARIABLE
    hr      \* the hour the hand points at, 1 to 12

vars == << hr >>

TypeOK == hr \in 1..12

Init == hr = 12

\* The hand moves on to the next hour.
Advance ==
    /\ hr' = IF hr = 12 THEN 1 ELSE hr + 1

Next ==
    \/ Advance

Spec == Init /\ []Next
=============================================================================
