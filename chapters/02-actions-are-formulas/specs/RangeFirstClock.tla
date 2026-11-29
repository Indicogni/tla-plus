\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE RangeFirstClock ---------------------------
(* HourClock with a range for the new hour written first. TLC reads
   "hour' \in S" as "try every value in S", so this order works: the range
   offers twelve candidates and the equation keeps one. *)
EXTENDS Naturals

VARIABLE
    hour    \* the hour the hand points at, 1 to 12

vars == << hour >>

TypeOK == hour \in 1..12

Init == hour = 12

\* The one change from HourClock: a range for hour' comes first.
\* "\in" is read "is an element of".
Tick ==
    /\ hour' \in 1..12
    /\ hour' = IF hour = 12 THEN 1 ELSE hour + 1

Next == Tick

Spec == Init /\ [][Next]_vars

\* Witness: the clock reaches 11 only after eleven ticks from 12, so a clock
\* whose Tick does nothing, or jumps, does not get here the same way.
ElevenOClock == hour = 11
=============================================================================
