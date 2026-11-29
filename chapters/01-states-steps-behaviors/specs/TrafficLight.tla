\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE TrafficLight -----------------------------
(* A traffic light at a pedestrian crossing. The car light cycles red, green,
   yellow, red. The walk signal may come on only while the car light is red,
   and the cars get green only after it has gone off again. It abstracts away
   timers, the request button, sensors and the other road. This is the TLA+
   twin of the builder model labs/models/state-graph/TrafficLight.json. *)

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

\* Cars get green only when nobody has been told to walk.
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

\* Pedestrians may walk only while the cars face red.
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

\* Witnesses: someone was told to walk, and the cars got as far as yellow,
\* which takes a Go and then a Slow.
Walking == walk = TRUE
Amber == light = "yellow"

\* The claim 01-04 argues in prose, checked by TrafficLight.safe.cfg: cars
\* never have green while people are told to walk.
NoWalkOnGreen == ~(light = "green" /\ walk)
=============================================================================
