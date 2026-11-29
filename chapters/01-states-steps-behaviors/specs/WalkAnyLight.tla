\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE WalkAnyLight -----------------------------
(* TrafficLight with the other guard deleted: Walk no longer waits for the
   car light to be red, while Go still waits for walk to be off. Everything
   else is the same. It is evidence for 01-04's claim that both guards are
   needed: CarelessTrafficLight deletes Go's, this module deletes Walk's,
   and either way cars and walkers can overlap. 01-04's Core quotes its
   count of generated states; no lesson asks a learner to build it. *)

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

Go ==
    /\ light = "red"
    /\ walk = FALSE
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

\* The only change from TrafficLight: the light = "red" guard is gone.
Walk ==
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

\* Witness: cars on green while people are told to walk. Here it takes a
\* Go and then a Walk.
WalkOnGreen == light = "green" /\ walk = TRUE

\* The claim 01-04 argues for the finished light, which
\* WalkAnyLight.unsafe.cfg shows this light breaks.
NoWalkOnGreen == ~WalkOnGreen
=============================================================================
