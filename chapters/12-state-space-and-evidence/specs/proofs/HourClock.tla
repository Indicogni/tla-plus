\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE HourClock -------------------------------
(* A wall clock that shows only the hour. Each tick moves it on by one, and
   after 12 comes 1. It abstracts away minutes, time zones and the battery.
   HourClockProof.tla next to this file states and proves TypeOK for it. *)
EXTENDS Naturals

VARIABLE
    hour    \* the hour the clock shows, 1 to 12

TypeOK == hour \in 1..12

\* The clock is set to 1 when it is hung on the wall.
Init == hour = 1

Tick == hour' = IF hour = 12 THEN 1 ELSE hour + 1

Next == Tick

Spec == Init /\ [][Next]_hour

\* Witness: the clock has ticked all the way round to its last hour.
AtTwelve == hour = 12
=============================================================================
