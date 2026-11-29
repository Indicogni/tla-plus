\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE TrafficLightStarter --------------------------
(* The half-built traffic light that lesson 01-04 opens in the builder: both
   variables, but only the Go and Slow actions. Nothing ever changes walk,
   and nothing leads out of yellow. This is the TLA+ twin of the builder
   model labs/models/state-graph/TrafficLightStarter.json. *)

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

Next ==
    \/ Go
    \/ Slow

Spec == Init /\ [][Next]_vars
=============================================================================
