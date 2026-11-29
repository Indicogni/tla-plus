\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE GluedClock -------------------------------
(* A clock whose hour hand is glued at 12. Every step it takes leaves the hand
   where it is. The cfg asks whether this is a valid hour clock. *)
EXTENDS Naturals

VARIABLE
    hr      \* the hour the hand points at; it stays at 12

vars == << hr >>

TypeOK == hr \in 1..12

Init == hr = 12

\* The only thing the glued hand does: nothing.
Stay ==
    /\ UNCHANGED hr

Next ==
    \/ Stay

Spec == Init /\ [][Next]_vars

\* The hour clock's whole spec, read as a claim about this module's hr.
Hour == INSTANCE HourClock
HourSpec == Hour!Spec
=============================================================================
