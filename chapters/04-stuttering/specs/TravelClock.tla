\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE TravelClock ------------------------------
(* A travel clock: HourMinuteClock plus two time-zone buttons, which move the
   hour hand one hour forward or back and leave the minute hand alone. *)
EXTENDS Naturals

VARIABLES
    hr,     \* the hour the hour hand points at, 1 to 12
    min     \* the minute the minute hand points at, 0 to 59

vars == << hr, min >>

TypeOK ==
    /\ hr \in 1..12
    /\ min \in 0..59

Init ==
    /\ hr = 12
    /\ min = 0

TickMinute ==
    /\ min < 59
    /\ min' = min + 1
    /\ UNCHANGED hr

TickHour ==
    /\ min = 59
    /\ min' = 0
    /\ hr' = IF hr = 12 THEN 1 ELSE hr + 1

\* The "east" button: one time zone forward.
ZoneForward ==
    /\ hr' = IF hr = 12 THEN 1 ELSE hr + 1
    /\ UNCHANGED min

\* The "west" button: one time zone back.
ZoneBack ==
    /\ hr' = IF hr = 1 THEN 12 ELSE hr - 1
    /\ UNCHANGED min

Next ==
    \/ TickMinute
    \/ TickHour
    \/ ZoneForward
    \/ ZoneBack

Spec == Init /\ [][Next]_vars

\* A clock sold only to travellers heading east: no west button.
EastNext ==
    \/ TickMinute
    \/ TickHour
    \/ ZoneForward

EastSpec == Init /\ [][EastNext]_vars

\* Witness: one minute before 12:00.
AlmostNoon == hr = 11 /\ min = 59

\* The hour clock's whole spec, read as a claim about this module's hr.
Hour == INSTANCE HourClock
HourSpec == Hour!Spec

\* The step half of HourSpec on its own: every step is an hour clock step,
\* or leaves hr alone. (The other half, Hour!Init, says hr starts at 12.)
HourSteps == [][Hour!Next]_hr
=============================================================================
