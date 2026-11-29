\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE RobotDock ------------------------------
(* A robot vacuum and its charging dock. When the battery runs low the robot
   heads home, and it can dock only while it sees the dock's beacon. The
   beacon blinks: on, off, on, off, for ever. It abstracts away the room, the
   battery level and the dust. *)
EXTENDS Naturals

VARIABLES
    robot,      \* "cleaning", "homing" or "docked"
    beacon      \* TRUE while the beacon is lit

vars == << robot, beacon >>

TypeOK ==
    /\ robot \in {"cleaning", "homing", "docked"}
    /\ beacon \in BOOLEAN

Init ==
    /\ robot = "cleaning"
    /\ beacon = TRUE

Blink ==
    /\ beacon' = ~beacon
    /\ UNCHANGED robot

Home ==
    /\ robot = "cleaning"
    /\ robot' = "homing"
    /\ UNCHANGED beacon

Dock ==
    /\ robot = "homing"
    /\ beacon
    /\ robot' = "docked"
    /\ UNCHANGED beacon

Next ==
    \/ Blink
    \/ Home
    \/ Dock

Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ WF_vars(Blink)       \* the beacon's circuit keeps running
    /\ WF_vars(Home)        \* a low battery always sends the robot home
\* >>> GAP g1 (core): the fairness the dock needs, given that the beacon blinks.
    /\ SF_vars(Dock)        \* lit infinitely often, so it docks
\* <<< GAP g1

\* The owner's requirement: the robot ends up on its dock.
EventuallyDocked == <>(robot = "docked")

\* Witness: the robot is docked.
Docked == robot = "docked"
=============================================================================
