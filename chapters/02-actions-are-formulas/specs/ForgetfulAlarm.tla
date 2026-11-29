\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE ForgetfulAlarm ----------------------------
(* AlarmClock with one line missing: Tick no longer says what happens to the
   alarm. Kept to show what TLC does with an action that leaves a variable
   unmentioned. Everything else is exactly AlarmClock. *)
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

\* The one change from AlarmClock: Tick never mentions alarm.
Tick ==
    /\ alarm # "ringing"
    /\ hour' = IF hour = 12 THEN 1 ELSE hour + 1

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

\* AlarmClock's witness, kept as it was. ForgetfulAlarm.cfg does not use it.
Ringing == alarm = "ringing"
=============================================================================
