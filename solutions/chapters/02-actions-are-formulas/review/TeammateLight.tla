\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE TeammateLight ----------------------------
(* The teammate's spec from review/TrafficLight.tla, unchanged except for
   its name and the added OneRoadRed below. Kept so that the claim "the
   teammate's junction reaches a state with no red light" is checked.

   The lights at the Mill Street junction: one light for the north-south
   road and one for the east-west road. Each light cycles red, green, yellow,
   red. A light may turn green only while the other road has red. Timers,
   sensors and pedestrian signals are left out for now. *)

VARIABLES
    ns,     \* the north-south light: "red", "green" or "yellow"
    ew      \* the east-west light: "red", "green" or "yellow"

vars == << ns, ew >>

Colours == {"red", "green", "yellow"}

TypeOK ==
    /\ ns \in Colours
    /\ ew \in Colours

\* Both roads start on red.
Init ==
    /\ ns = "red"
    /\ ew = "red"

NSGo ==
    /\ ns = "red"
    /\ ew = "red"
    /\ ns' = "green"
    /\ UNCHANGED ew

NSSlow ==
    /\ ns = "green"
    /\ ns' = "yellow"
    /\ UNCHANGED ew

NSStop ==
    /\ ns = "yellow"
    /\ ns' = "red"
    /\ UNCHANGED ew

EWGo ==
    /\ ew = "red"
    /\ ew' = "green"
    /\ UNCHANGED ns

EWSlow ==
    /\ ew = "green"
    /\ ew' = "yellow"
    /\ UNCHANGED ns

EWStop ==
    /\ ew = "yellow"
    /\ ew' = "red"
    /\ UNCHANGED ns

\* Either road may be the next to change.
Next ==
    \/ NSGo
    \/ NSSlow
    \/ NSStop
    \/ EWGo
    \/ EWSlow
    \/ EWStop

Spec == Init /\ [][Next]_vars

\* Added by the course: the requirement the PR states in prose.
OneRoadRed == ns = "red" \/ ew = "red"

\* Witnesses: each road gets its green.
NorthSouthGreen == ns = "green"
EastWestGreen == ew = "green"
=============================================================================
