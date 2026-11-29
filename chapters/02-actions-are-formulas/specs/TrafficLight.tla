\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE TrafficLight -----------------------------
(* A traffic light at a pedestrian crossing: the cars' light and the walk
   signal. While the cars have red and nobody is walking, either the cars get
   green next or the pedestrians get "walk" next; the spec does not say which.
   It abstracts away timers, the request button, sensors and how long each
   colour lasts. Its actions and reachable states are those of the
   TrafficLight model in chapter 01's state-graph builder; this copy adds the
   requirement SafeCrossing. *)

VARIABLES
    light,  \* the cars' light: "red", "green" or "yellow"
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

\* "\/" is read "or". Each disjunct is one kind of step the light may take.
Next ==
    \/ Go
    \/ Slow
    \/ Stop
    \/ Walk
    \/ EndWalk

Spec == Init /\ [][Next]_vars

\* The requirement: the walk signal is on only while the cars have red.
SafeCrossing == walk => light = "red"

\* Witnesses: someone was told to walk, and the cars got as far as yellow,
\* which takes a Go and then a Slow.
Walking == walk = TRUE
Amber == light = "yellow"
=============================================================================
