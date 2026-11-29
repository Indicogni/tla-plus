\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE Dumbwaiter -----------------------------
(* A dumbwaiter: a small lift that carries trays between the floors of a
   house, 1 to Top. Each floor has a call button and a hatch onto the shaft.
   The car sweeps: it keeps going one way while anyone further that way is
   waiting, then turns round. It abstracts away the trays, the motor and
   time: one step moves the car one floor or works one hatch. *)
EXTENDS Naturals

CONSTANT Top  \* the grader uses 3: the smallest building where the car
              \* can pass a floor on its way to another one

Floors == 1..Top

VARIABLES
    car,   \* the floor the car is at
    dir,   \* "up" or "down": the way the car is sweeping
    calls, \* the floors whose button has been pressed and not yet answered
    hatch  \* hatch[f] is "open" or "closed"

vars == << car, dir, calls, hatch >>

\* >>> GAP g1 (gate): what kind of value each variable holds.
TypeOK == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (gate): the start, as the requirement describes it.
Init == FALSE                                \* GAP
\* <<< GAP g2

\* >>> GAP g3 (gate): someone presses the button at floor f.
Call(f) == FALSE                             \* GAP
\* <<< GAP g3

\* >>> GAP g4 (gate): the hatch opens at the car's floor, which answers the call there.
Open == FALSE                                \* GAP
\* <<< GAP g4

\* >>> GAP g5 (gate): the open hatch closes.
Close == FALSE                               \* GAP
\* <<< GAP g5

\* >>> GAP g6 (gate): one floor up, as the requirement allows.
Up == FALSE                                  \* GAP
\* <<< GAP g6

\* >>> GAP g7 (gate): one floor down, as the requirement allows.
Down == FALSE                                \* GAP
\* <<< GAP g7

\* >>> GAP g8 (gate): the sweep turns round.
Turn == FALSE                                \* GAP
\* <<< GAP g8

Next ==
    \/ \E f \in Floors : Call(f)
    \/ Open
    \/ Close
    \/ Up
    \/ Down
    \/ Turn

\* >>> GAP g9 (gate): the behaviors, plus the assumption your Liveness needs. Say in a comment what it assumes.
Spec == Init /\ [][Next]_vars                \* GAP
\* <<< GAP g9

\* The witness your cfg must reach: the hatch opens at the top floor.
ServedTop == hatch[Top] = "open"
=============================================================================
