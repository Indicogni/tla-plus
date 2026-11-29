\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE LooseAlarm ------------------------------
(* AlarmClock with Tick's frame replaced by what the logic says when an action
   does not mention alarm: the new alarm can be anything. TLC cannot run
   "anything", so this module lets it be any value TypeOK allows, which is the
   closest picture TLC can draw. Everything else is exactly AlarmClock. *)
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

\* The one change from AlarmClock: in place of UNCHANGED alarm, the new alarm
\* may be any of its three values.
Tick ==
    /\ alarm # "ringing"
    /\ hour' = IF hour = 12 THEN 1 ELSE hour + 1
    /\ alarm' \in {"off", "on", "ringing"}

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

\* AlarmClock's witness, kept as it was. LooseAlarm's cfgs do not use it:
\* here one Tick from the start may set the alarm ringing.
Ringing == alarm = "ringing"

\* Witness for the explore cfg: an alarm ringing at 1, which AlarmClock never does.
RingingAtOne == alarm = "ringing" /\ hour = 1
=============================================================================
