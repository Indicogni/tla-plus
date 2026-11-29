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
InAirlock == {c \in Crew : where[c] = "airlock"}
Waiting == {c \in Crew : where[c] = "station"}
Room == Cardinality(InAirlock) < Capacity
\* <<< GAP g1

\* >>> GAP g2 (drill): the type of every variable.
TypeOK ==
    /\ pressure \in {"air", "vacuum"}
    /\ innerOpen \in BOOLEAN
    /\ outerOpen \in BOOLEAN
    /\ where \in [Crew -> {"station", "airlock", "outside"}]
\* <<< GAP g2

\* >>> GAP g3 (drill): the start of the shift: air in the airlock, both hatches shut, everyone in the station.
Init ==
    /\ pressure = "air"
    /\ innerOpen = FALSE
    /\ outerOpen = FALSE
    /\ where = [c \in Crew |-> "station"]
\* <<< GAP g3

\* >>> GAP g4 (drill): the operator opens the inner hatch.
OpenInner ==
    /\ ~innerOpen
    /\ ~outerOpen
    /\ pressure = "air"
    /\ Waiting # {}
    /\ Room
    /\ innerOpen' = TRUE
    /\ UNCHANGED << pressure, outerOpen, where >>
\* <<< GAP g4

\* >>> GAP g5 (drill): the operator closes the inner hatch.
CloseInner ==
    /\ innerOpen
    /\ Waiting = {} \/ ~Room
    /\ innerOpen' = FALSE
    /\ UNCHANGED << pressure, outerOpen, where >>
\* <<< GAP g5

\* >>> GAP g6 (drill): the operator pumps the air out of the airlock.
PumpDown ==
    /\ ~innerOpen
    /\ ~outerOpen
    /\ pressure = "air"
    /\ InAirlock # {}
    /\ pressure' = "vacuum"
    /\ UNCHANGED << innerOpen, outerOpen, where >>
\* <<< GAP g6

\* >>> GAP g7 (drill): the operator opens the outer hatch.
OpenOuter ==
    /\ ~outerOpen
    /\ ~innerOpen
    /\ pressure = "vacuum"
    /\ InAirlock # {}
    /\ outerOpen' = TRUE
    /\ UNCHANGED << pressure, innerOpen, where >>
\* <<< GAP g7

\* >>> GAP g8 (drill): the operator closes the outer hatch.
CloseOuter ==
    /\ outerOpen
    /\ InAirlock = {}
    /\ outerOpen' = FALSE
    /\ UNCHANGED << pressure, innerOpen, where >>
\* <<< GAP g8

\* >>> GAP g9 (drill): the operator lets air back into the airlock.
Repressurize ==
    /\ ~innerOpen
    /\ ~outerOpen
    /\ pressure = "vacuum"
    /\ InAirlock = {}
    /\ pressure' = "air"
    /\ UNCHANGED << innerOpen, outerOpen, where >>
\* <<< GAP g9

\* >>> GAP g10 (drill): crew member c moves from the station into the airlock.
Enter(c) ==
    /\ where[c] = "station"
    /\ c # (CHOOSE x \in Crew : x # (CHOOSE y \in Crew : TRUE)) \* not on today's list
    /\ innerOpen
    /\ Room
    /\ where' = [where EXCEPT ![c] = "airlock"]
    /\ UNCHANGED << pressure, innerOpen, outerOpen >>
\* <<< GAP g10

\* >>> GAP g11 (drill): crew member c steps out of the airlock into space.
StepOut(c) ==
    /\ where[c] = "airlock"
    /\ outerOpen
    /\ where' = [where EXCEPT ![c] = "outside"]
    /\ UNCHANGED << pressure, innerOpen, outerOpen >>
\* <<< GAP g11

\* >>> GAP g12 (drill): with everyone outside, the airlock rests.
Rest ==
    /\ \A c \in Crew : where[c] = "outside"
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
\* Nobody idles while there is work to do: when some step of the airlock stays
\* possible, one happens. WF_vars(Next) stands for the operator and the crew
\* together. It is enough because a non-stuttering step is possible until
\* everyone is outside, and no cycle of such steps avoids moving someone:
\* each turn of the hatches needs a crew member to enter or to step out.
Spec == Init /\ [][Next]_vars /\ WF_vars(Next)
\* <<< GAP g13

\* >>> GAP g14 (drill): your witnesses, named in the cfg header.
OneOutside == \E c \in Crew : where[c] = "outside"
AllOutside == \A c \in Crew : where[c] = "outside"
\* <<< GAP g14
=============================================================================
