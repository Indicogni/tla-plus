\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE AlarmClock ------------------------------
(* An hour clock with an alarm set for 7. The alarm can be switched on or off.
   While the hand is at 7 and the alarm is on, it may start ringing, and then
   it rings until someone stops it. Nothing forces it to ring: the hand may
   also move on. It abstracts away minutes, morning and afternoon, and
   snoozing. *)
EXTENDS Naturals

VARIABLES
    hour,   \* the hour the hand points at, 1 to 12
    alarm   \* "off", "on" (set for 7), or "ringing"

vars == << hour, alarm >>

TypeOK ==
    /\ hour \in 1..12
    /\ alarm \in {"off", "on", "ringing"}

Init ==
    /\ hour = 12
    /\ alarm = "off"

\* The hand moves on. Nobody sleeps through the alarm in this model: while it
\* rings, the hour does not change until someone stops it.
Tick ==
    /\ alarm # "ringing"
    /\ hour' = IF hour = 12 THEN 1 ELSE hour + 1
    /\ UNCHANGED alarm

\* The switch on the back: on becomes off, off becomes on.
Toggle ==
    /\ alarm # "ringing"
    /\ alarm' = IF alarm = "on" THEN "off" ELSE "on"
    /\ UNCHANGED hour

Ring ==
    /\ hour = 7
    /\ alarm = "on"
    /\ alarm' = "ringing"
    /\ UNCHANGED hour

\* Pressing the button silences the alarm and leaves it set for tomorrow.
Stop ==
    /\ alarm = "ringing"
    /\ alarm' = "on"
    /\ UNCHANGED hour

Next ==
    \/ Tick
    \/ Toggle
    \/ Ring
    \/ Stop

Spec == Init /\ [][Next]_vars

\* The requirement: the alarm rings only at 7. "=>" is read "implies".
RingsAtSeven == alarm = "ringing" => hour = 7

\* Witness: ringing needs the alarm switched on and seven ticks.
Ringing == alarm = "ringing"
=============================================================================
