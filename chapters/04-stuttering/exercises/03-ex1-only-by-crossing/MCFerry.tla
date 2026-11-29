\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE MCFerry --------------------------------
(* The course's checks of your SideRule, on three ferries that each add one
   step to Next. Two change banks without a Cross step, so a SideRule that
   states the harbour master's rule must catch them. The third only lets
   cars off one at a time, so the rule must let it pass. Leave this file as
   it is. *)
EXTENDS Ferry

\* The empty ferry drifts across on the current.
Drift ==
    /\ cars = 0
    /\ side' = IF side = "north" THEN "south" ELSE "north"
    /\ UNCHANGED cars

DriftNext ==
    \/ Next
    \/ Drift

DriftSpec == Init /\ [][DriftNext]_vars

\* A late car drives aboard as the ferry pulls away: the ferry changes banks
\* in a step that also changes the cars aboard.
LateBoard ==
    /\ cars > 0
    /\ cars < Capacity
    /\ side' = IF side = "north" THEN "south" ELSE "north"
    /\ cars' = cars + 1

LateNext ==
    \/ Next
    \/ LateBoard

LateSpec == Init /\ [][LateNext]_vars

\* One car drives off and the others stay aboard. The bank does not change.
DriveOff ==
    /\ cars > 0
    /\ cars' = cars - 1
    /\ UNCHANGED side

OneByOneNext ==
    \/ Next
    \/ DriveOff

OneByOneSpec == Init /\ [][OneByOneNext]_vars
=============================================================================
