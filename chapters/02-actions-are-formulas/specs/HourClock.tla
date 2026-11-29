\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE HourClock ------------------------------
(* A clock face that shows only the hour. Each step, the hand moves on by one
   hour. It abstracts away minutes, morning and afternoon, and how long an
   hour takes: the model is about which hour can follow which. *)
EXTENDS Naturals

VARIABLE
    hour    \* the hour the hand points at, 1 to 12

vars == << hour >>

TypeOK == hour \in 1..12

Init == hour = 12

\* A claim about two states: the new hour is the old hour plus one, except
\* that 12 is followed by 1.
Tick ==
    /\ hour' = IF hour = 12 THEN 1 ELSE hour + 1

Next == Tick

Spec == Init /\ [][Next]_vars

\* Witness: the clock reaches 11 only after eleven ticks from 12, so a clock
\* whose Tick does nothing, or jumps, does not get here the same way.
ElevenOClock == hour = 11
=============================================================================
