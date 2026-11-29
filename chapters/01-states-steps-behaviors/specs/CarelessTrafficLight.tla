\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE CarelessTrafficLight -------------------------
(* TrafficLight with one guard deleted: Go no longer waits for the walk
   signal to go off. Everything else is the same. It is the model a learner
   builds in the 01-04 Core task, to see what a missing guard lets in. *)

VARIABLES
    light,  \* the car light: "red", "green" or "yellow"
    walk    \* TRUE while the pedestrian signal says walk

vars == << light, walk >>

TypeOK ==
    /\ light \in {"red", "green", "yellow"}
    /\ walk \in BOOLEAN

Init ==
    /\ light = "red"
    /\ walk = FALSE

\* The only change from TrafficLight: the walk = FALSE guard is gone.
Go ==
    /\ light = "red"
    /\ light' = "green"
    /\ UNCHANGED walk

Slow ==
    /\ light = "green"
    /\ light' = "yellow"
    /\ UNCHANGED walk

Stop ==
    /\ light = "yellow"
    /\ light' = "red"
    /\ UNCHANGED walk

Walk ==
    /\ light = "red"
    /\ walk = FALSE
    /\ walk' = TRUE
    /\ UNCHANGED light

EndWalk ==
    /\ walk = TRUE
    /\ walk' = FALSE
    /\ UNCHANGED light

Next ==
    \/ Go
    \/ Slow
    \/ Stop
    \/ Walk
    \/ EndWalk

Spec == Init /\ [][Next]_vars

\* Witness: what the deleted guard used to rule out, cars on green while
\* people are told to walk. It takes a Walk and then a Go.
WalkOnGreen == light = "green" /\ walk = TRUE

\* The finished light's claim, which CarelessTrafficLight.unsafe.cfg shows
\* this light breaks.
NoWalkOnGreen == ~WalkOnGreen
=============================================================================
