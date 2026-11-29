\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE ClockRadio -------------------------------
(* A bedside clock radio: an hour display and a volume knob. The hour moves
   on by itself; the knob turns up and down; one button mutes the radio. It
   abstracts away minutes, the alarm and the tuner. *)
EXTENDS Naturals

CONSTANT
    Loudest     \* the top of the volume knob; the cfg uses 3, so the knob
                \* has a bottom, a top and a middle

VARIABLES
    hr,         \* the hour on the display, 1 to 12
    volume      \* the volume, 0 (silent) to Loudest

vars == << hr, volume >>

TypeOK ==
    /\ hr \in 1..12
    /\ volume \in 0..Loudest

Init ==
    /\ hr = 12
    /\ volume = 1

\* The display moves on to the next hour.
Advance ==
    /\ hr' = IF hr = 12 THEN 1 ELSE hr + 1
    /\ UNCHANGED volume

Louder ==
    /\ volume < Loudest
    /\ volume' = volume + 1
    /\ UNCHANGED hr

Quieter ==
    /\ volume > 0
    /\ volume' = volume - 1
    /\ UNCHANGED hr

\* >>> GAP g1 (core): the mute button silences the radio. It is a radio button, not a clock button.
Mute ==
    /\ volume > 0
    /\ volume' = 0
    /\ hr' = 12                              \* GAP
\* <<< GAP g1

Next ==
    \/ Advance
    \/ Louder
    \/ Quieter
    \/ Mute

Spec == Init /\ [][Next]_vars

\* Witness: loud, late in the morning.
LoudAtEleven == hr = 11 /\ volume = Loudest

\* ---------------------------------------------------------------------------
\* The question this exercise asks: is the display a valid hour clock?
\* Hour!Spec is HourClock's whole spec, about this module's hr. HourSteps is
\* its step half: every step is an hour clock step or leaves hr alone. (The
\* other half, Hour!Init, says hr starts at 12, which Init already says.)
Hour == INSTANCE HourClock
HourSteps == [][Hour!Next]_hr

\* The mute button's own rule: a Mute step leaves the hour as it was. The
\* hour clock's spec cannot say this, since a Mute that moved the hour on by
\* one would be an hour clock step.
MuteKeepsHour == [][Mute => UNCHANGED hr]_vars

\* The mute button's other job takes two formulas. First, every Mute step
\* that changes anything leaves the radio silent: a Mute that could also
\* turn the volume up, or only lower it, fails here.
MuteGoesSilent == [][Mute => volume' = 0]_vars

\* Second, as an invariant: whenever the radio plays, a Mute step can
\* silence it. A property in a box could not say this: a Mute that changed
\* nothing would be a stuttering step, which every box allows.
MuteSilences == volume > 0 => ENABLED (Mute /\ volume' = 0)
=============================================================================
