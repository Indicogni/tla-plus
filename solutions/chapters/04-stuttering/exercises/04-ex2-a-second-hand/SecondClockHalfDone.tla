\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE SecondClockHalfDone --------------------------
(* The second clock as it stands after gap g1 and before gap g2: TickSecond
   is written, TickHour is still the starter's, which says nothing about sec.
   Kept so that step 2 of the exercise README is checked: TLC stops with an
   error in TickHour that names sec. *)
EXTENDS Naturals

VARIABLES hr, min, sec

vars == << hr, min, sec >>

TypeOK ==
    /\ hr \in 1..12
    /\ min \in 0..59
    /\ sec \in 0..59

Init ==
    /\ hr = 12
    /\ min = 0
    /\ sec = 0

TickSecond ==
    /\ sec < 59
    /\ sec' = sec + 1
    /\ UNCHANGED << hr, min >>

TickMinute ==
    /\ sec = 59
    /\ min < 59
    /\ sec' = 0
    /\ min' = min + 1
    /\ UNCHANGED hr

\* The starter's TickHour, unchanged.
TickHour ==
    /\ min = 59
    /\ min' = 0
    /\ hr' = IF hr = 12 THEN 1 ELSE hr + 1

Next ==
    \/ TickSecond
    \/ TickMinute
    \/ TickHour

Spec == Init /\ [][Next]_vars
=============================================================================
