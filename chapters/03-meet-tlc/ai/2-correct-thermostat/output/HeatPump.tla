\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE HeatPump ------------------------------
(* A heat pump that keeps a room's temperature inside [Low, High].

   - reading: the room temperature in whole degrees.
   - mode:    "heat" while the pump runs, "idle" otherwise.

   The room drifts by one degree per step: up while heating, down while
   idle. The controller starts heating when the reading reaches Low and
   stops when it reaches High. Real time, power use and sensor error are
   left out. *)
EXTENDS Naturals

CONSTANTS
    Low,    \* lowest allowed reading; the cfg uses 18
    High    \* highest allowed reading; the cfg uses 21, so the room can
            \* both rise and fall between two switches

ASSUME Low < High

VARIABLES reading, mode

vars == << reading, mode >>

TypeOK ==
    /\ reading \in Nat
    /\ mode \in {"heat", "idle"}

\* The requirement: the reading never leaves [Low, High].
InBand == Low <= reading /\ reading <= High

Init ==
    /\ reading \in Low..High
    /\ mode = "idle"

RoomWarms ==
    /\ mode = "heat"
    /\ reading < High
    /\ reading' = reading + 1
    /\ UNCHANGED mode

RoomCools ==
    /\ mode = "idle"
    /\ reading > Low
    /\ reading' = reading - 1
    /\ UNCHANGED mode

StartHeating ==
    /\ mode = "idle"
    /\ reading = Low
    /\ mode' = "heat"
    /\ UNCHANGED reading

StopHeating ==
    /\ mode = "heat"
    /\ reading = High
    /\ mode' = "idle"
    /\ UNCHANGED reading

Next ==
    \/ RoomWarms
    \/ RoomCools
    \/ StartHeating
    \/ StopHeating

Spec == Init /\ [][Next]_vars

\* Witnesses: the pump heats, and it heats the room all the way to High.
Heating == mode = "heat"
AtHighWhileHeating == reading = High /\ mode = "heat"
=============================================================================
