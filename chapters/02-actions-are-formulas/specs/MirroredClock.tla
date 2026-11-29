\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MirroredClock -----------------------------
(* HourClock with the equation in Tick written the other way round. In the
   logic, a = b and b = a say the same thing, so this is the same clock. It is
   kept to show what TLC does with it. *)
EXTENDS Naturals

VARIABLE
    hour    \* the hour the hand points at, 1 to 12

vars == << hour >>

TypeOK == hour \in 1..12

Init == hour = 12

\* The one change from HourClock: the primed variable is on the right.
Tick ==
    /\ (IF hour = 12 THEN 1 ELSE hour + 1) = hour'

Next == Tick

Spec == Init /\ [][Next]_vars

ElevenOClock == hour = 11
=============================================================================
