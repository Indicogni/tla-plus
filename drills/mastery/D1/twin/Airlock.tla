\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Airlock -------------------------------
(* The airlock of a space station. It has an inner hatch to the station and
   an outer hatch to space; an operator works the hatches and the pumps that
   empty and refill it with air. Today every crew member is going outside.
   It abstracts away the pressure between air and vacuum, the suits, and how
   long anything takes. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Crew,       \* the crew; the grader uses {c1, c2, c3}, model values:
                \* three people queue for an airlock that holds two
    Capacity    \* people the airlock holds; the grader uses 2, so a full
                \* airlock cycles while one person waits inside the station

VARIABLES
    pressure,   \* the atmosphere in the airlock: "air" or "vacuum"
    innerOpen,  \* TRUE while the inner hatch is open
    outerOpen,  \* TRUE while the outer hatch is open
    where       \* where[c]: "station", "airlock" or "outside"

vars == << pressure, innerOpen, outerOpen, where >>

\* >>> GAP g1 (drill): helper definitions, if you want any.
\* Write any helpers here, then delete this line.  \* GAP
\* <<< GAP g1

\* >>> GAP g2 (drill): the type of every variable.
TypeOK == TRUE                               \* GAP
\* <<< GAP g2

\* >>> GAP g3 (drill): the start of the shift: air in the airlock, both hatches shut, everyone in the station.
Init == FALSE                                \* GAP
\* <<< GAP g3

\* >>> GAP g4 (drill): the operator opens the inner hatch.
OpenInner ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g4

\* >>> GAP g5 (drill): the operator closes the inner hatch.
CloseInner ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g5

\* >>> GAP g6 (drill): the operator pumps the air out of the airlock.
PumpDown ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g6

\* >>> GAP g7 (drill): the operator opens the outer hatch.
OpenOuter ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g7

\* >>> GAP g8 (drill): the operator closes the outer hatch.
CloseOuter ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g8

\* >>> GAP g9 (drill): the operator lets air back into the airlock.
Repressurize ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g9

\* >>> GAP g10 (drill): crew member c moves from the station into the airlock.
Enter(c) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g10

\* >>> GAP g11 (drill): crew member c steps out of the airlock into space.
StepOut(c) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g11

\* >>> GAP g12 (drill): with everyone outside, the airlock rests.
Rest ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g12

Next ==
    \/ OpenInner
    \/ CloseInner
    \/ PumpDown
    \/ OpenOuter
    \/ CloseOuter
    \/ Repressurize
    \/ \E c \in Crew : Enter(c)
    \/ \E c \in Crew : StepOut(c)
    \/ Rest

\* >>> GAP g13 (drill): the behavior spec, with the fairness your Liveness needs.
Spec == Init /\ [][Next]_vars                \* GAP
\* <<< GAP g13

\* >>> GAP g14 (drill): your witnesses, named in the cfg header.
OneOutside == FALSE                          \* GAP
AllOutside == FALSE                          \* GAP
\* <<< GAP g14
=============================================================================
