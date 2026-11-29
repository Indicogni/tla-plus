\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE RestingClock ------------------------------
(* A teammate's copy of HourClock with one more action, Rest, added "so the
   clock is allowed to wait between hours". Everything else is the same. *)
EXTENDS Naturals

VARIABLE
    hr      \* the hour the hand points at, 1 to 12

vars == << hr >>

TypeOK == hr \in 1..12

Init == hr = 12

\* The hand moves on to the next hour.
Advance ==
    /\ hr' = IF hr = 12 THEN 1 ELSE hr + 1

\* The teammate's addition: the hand stays where it is.
Rest ==
    /\ UNCHANGED hr

Next ==
    \/ Advance
    \/ Rest

Spec == Init /\ [][Next]_vars

\* Witness: the hand has gone almost all the way round.
AlmostNoon == hr = 11
=============================================================================
