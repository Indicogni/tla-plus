\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE SecondClock ------------------------------
(* HourMinuteClock with a second hand added. The second hand moves one second
   at a time; when it passes 59 it goes back to 0 and the minute hand moves
   on. It abstracts away how long a second takes. *)
EXTENDS Naturals

VARIABLES
    hr,     \* the hour the hour hand points at, 1 to 12
    min,    \* the minute the minute hand points at, 0 to 59
    sec     \* the second the second hand points at, 0 to 59

vars == << hr, min, sec >>

TypeOK ==
    /\ hr \in 1..12
    /\ min \in 0..59
    /\ sec \in 0..59

Init ==
    /\ hr = 12
    /\ min = 0
    /\ sec = 0

\* >>> GAP g1 (core): the second hand moves on one second; the other two hands stay where they are.
TickSecond ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g1

\* At the end of a minute, the second hand goes back to 0 and the minute hand
\* moves on. (Already written for you: read it before you write g2.)
TickMinute ==
    /\ sec = 59
    /\ min < 59
    /\ sec' = 0
    /\ min' = min + 1
    /\ UNCHANGED hr

\* >>> GAP g2 (core): at the end of an hour, all three hands move. This is HourMinuteClock's TickHour, which knows nothing about seconds yet.
TickHour ==
    /\ min = 59                              \* GAP
    /\ min' = 0                              \* GAP
    /\ hr' = IF hr = 12 THEN 1 ELSE hr + 1   \* GAP
\* <<< GAP g2

Next ==
    \/ TickSecond
    \/ TickMinute
    \/ TickHour

Spec == Init /\ [][Next]_vars

\* Witness: one second before 12:00:00.
AlmostNoon == hr = 11 /\ min = 59 /\ sec = 59

\* ---------------------------------------------------------------------------
\* The course's checks. Leave them as they are.

\* Each hand on its own still behaves like a clock hand: the step of the
\* hour clock, of a minute counter, of a second counter.
Hour == INSTANCE HourClock
HourSteps == [][Hour!Next]_hr
MinuteSteps == [][min' = IF min = 59 THEN 0 ELSE min + 1]_min
SecondSteps == [][sec' = IF sec = 59 THEN 0 ELSE sec + 1]_sec

\* The minute hand moves only as the second hand passes 59.
MinuteOnTheMinute == [][sec = 59 /\ sec' = 0]_min

\* And when the second hand passes 59, the minute hand does move.
SecondsCarry == [][sec = 59 /\ sec' = 0 => min' # min]_sec
=============================================================================
