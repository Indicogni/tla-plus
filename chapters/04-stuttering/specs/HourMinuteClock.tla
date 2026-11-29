\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE HourMinuteClock ----------------------------
(* A clock with an hour hand and a minute hand. The minute hand moves one
   minute at a time; when it passes 59 it goes back to 0 and the hour hand
   moves on. It abstracts away seconds and how long a minute takes. *)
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

\* The minute hand moves on one minute; the hour hand stays where it is.
TickMinute ==
    /\ min < 59
    /\ min' = min + 1
    /\ UNCHANGED hr

\* At the top of the hour both hands move.
TickHour ==
    /\ min = 59
    /\ min' = 0
    /\ hr' = IF hr = 12 THEN 1 ELSE hr + 1

Next ==
    \/ TickMinute
    \/ TickHour

Spec == Init /\ [][Next]_vars

\* Witness: one minute before the clock comes back to 12:00. Reaching it
\* takes both actions, many times over.
AlmostNoon == hr = 11 /\ min = 59

\* ---------------------------------------------------------------------------
\* Properties the lessons check. None of them is part of the clock itself.

\* The hour clock's step, written for this module's hr. It is the same
\* formula as Advance in HourClock.tla.
HourNext == hr' = IF hr = 12 THEN 1 ELSE hr + 1

\* Two action properties that differ only in their subscript (lesson 04-03).
WatchesBoth == [][HourNext]_<< hr, min >>
WatchesHour == [][HourNext]_hr

\* The same action with the minute hand as the subscript (lesson 04-03,
\* IN YOUR EDITOR): aimed at the wrong variable, not narrower.
WatchesMinute == [][HourNext]_min

\* "The hour hand moves in every step" (lesson 04-04).
HourAlwaysMoves == [][hr' # hr]_hr

\* The hour clock's whole spec, read as a claim about this module's hr
\* (lessons 04-02 and 04-04). INSTANCE brings in HourClock's definitions
\* under the prefix Hour!, with its variable hr standing for ours.
Hour == INSTANCE HourClock
HourSpec == Hour!Spec
=============================================================================
