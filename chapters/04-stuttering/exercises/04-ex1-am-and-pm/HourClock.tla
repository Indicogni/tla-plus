\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE HourClock -------------------------------
(* The hour hand of a clock, and nothing else. It starts at 12 and moves
   forward one hour at a time; after 12 comes 1. It abstracts away minutes,
   seconds, and how long an hour takes. *)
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

Spec == Init /\ [][Next]_vars

\* Witness: the hand has gone almost all the way round, which takes every
\* Advance step but the last one.
AlmostNoon == hr = 11
=============================================================================
