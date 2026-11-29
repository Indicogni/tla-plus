\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE ClassifyClock -----------------------------
(* Evidence for classify items 5 and 8 of CP1: an hour-and-minute clock, and
   two action properties about its hour hand that differ only in their
   subscript. Abstracted away: seconds, and real hours of 60 minutes. *)
EXTENDS Naturals

CONSTANT Minutes  \* minutes per hour in the model; the cfgs use 3, enough
                  \* for a minute tick that leaves the hour alone

VARIABLES hr, min

vars == << hr, min >>

TypeOK ==
    /\ hr \in 1..12
    /\ min \in 0..(Minutes - 1)

Init ==
    /\ hr = 12
    /\ min = 0

\* The hour hand moves on by one.
HourTick == hr' = IF hr = 12 THEN 1 ELSE hr + 1

\* A minute passes; on the last minute of the hour the hour hand moves too.
Tick ==
    /\ min' = IF min = Minutes - 1 THEN 0 ELSE min + 1
    /\ IF min = Minutes - 1 THEN HourTick ELSE UNCHANGED hr

Next == Tick

Spec == Init /\ [][Next]_vars

\* Item 5: every step either moves the hour hand on by one or leaves hr alone.
HourOnlyOnTick == [][HourTick]_hr

\* The same action with the wider subscript: every step that changes hr or
\* min must move the hour hand. A minute tick breaks it.
HourOnEveryStep == [][HourTick]_vars

\* Witness for the passing cfg: the hour hand has moved at least once.
HourMoved == hr = 1
=============================================================================
