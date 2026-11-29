\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------------- MODULE Lift ----------------------------------
(* Evidence for transfer probe 1 of CP1: a lift that moves between floors
   and opens its doors. StuckLift checks this module's Spec as a property.
   Abstracted away: calls, buttons, weight, and time. *)
EXTENDS Naturals

CONSTANT Top \* the top floor; StuckLift.cfg uses 2

VARIABLES
    floor, \* the floor the lift is at, 0 to Top
    doors  \* "open" or "shut"

vars == << floor, doors >>

Init ==
    /\ floor = 0
    /\ doors = "shut"

Up ==
    /\ doors = "shut"
    /\ floor < Top
    /\ floor' = floor + 1
    /\ UNCHANGED doors

Down ==
    /\ doors = "shut"
    /\ floor > 0
    /\ floor' = floor - 1
    /\ UNCHANGED doors

Open ==
    /\ doors = "shut"
    /\ doors' = "open"
    /\ UNCHANGED floor

Close ==
    /\ doors = "open"
    /\ doors' = "shut"
    /\ UNCHANGED floor

Next ==
    \/ Up
    \/ Down
    \/ Open
    \/ Close

Spec == Init /\ [][Next]_vars
=============================================================================
