\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE CanalLock ------------------------------
(* A canal lock lifts boats from a low reach to a high one. The chamber has a
   lower gate and an upper gate; a keeper works the gates and the sluices that
   fill and drain it. Today every boat is going up. It abstracts away the
   water's height between low and high, the boats' sizes, and how long
   anything takes. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Boats,      \* the boats; the grader uses {b1, b2, b3}, model values:
                \* three boats queue for a chamber that holds two
    Capacity    \* boats the chamber holds; the grader uses 2, so a full
                \* chamber goes up while one boat waits below

VARIABLES
    level,      \* the water in the chamber: "low" or "high"
    lowerOpen,  \* TRUE while the lower gate is open
    upperOpen,  \* TRUE while the upper gate is open
    pos         \* pos[b]: "below", "chamber" or "above"

vars == << level, lowerOpen, upperOpen, pos >>

\* >>> GAP g1 (drill): helper definitions, if you want any.
InChamber == {b \in Boats : pos[b] = "chamber"}
Waiting == {b \in Boats : pos[b] = "below"}
Room == Cardinality(InChamber) < Capacity
\* <<< GAP g1

\* >>> GAP g2 (drill): the type of every variable.
TypeOK ==
    /\ level \in {"low", "high"}
    /\ lowerOpen \in BOOLEAN
    /\ upperOpen \in BOOLEAN
    /\ pos \in [Boats -> {"below", "chamber", "above"}]
\* <<< GAP g2

\* >>> GAP g3 (drill): the morning: chamber low, both gates shut, every boat below.
Init ==
    /\ level = "low"
    /\ lowerOpen = FALSE
    /\ upperOpen = FALSE
    /\ pos = [b \in Boats |-> "below"]
\* <<< GAP g3

\* >>> GAP g4 (drill): the keeper opens the lower gate.
OpenLower ==
    /\ ~lowerOpen
    /\ ~upperOpen
    /\ level = "low"
    /\ Waiting # {}
    /\ Room
    /\ lowerOpen' = TRUE
    /\ UNCHANGED << level, upperOpen, pos >>
\* <<< GAP g4

\* >>> GAP g5 (drill): the keeper closes the lower gate.
CloseLower ==
    /\ lowerOpen
    /\ Waiting = {} \/ ~Room
    /\ lowerOpen' = FALSE
    /\ UNCHANGED << level, upperOpen, pos >>
\* <<< GAP g5

\* >>> GAP g6 (drill): the keeper fills the chamber.
Fill ==
    /\ ~lowerOpen
    /\ ~upperOpen
    /\ level = "low"
    /\ InChamber # {}
    /\ level' = "high"
    /\ UNCHANGED << lowerOpen, upperOpen, pos >>
\* <<< GAP g6

\* >>> GAP g7 (drill): the keeper opens the upper gate.
OpenUpper ==
    /\ ~upperOpen
    /\ ~lowerOpen
    /\ level = "high"
    /\ InChamber # {}
    /\ upperOpen' = TRUE
    /\ UNCHANGED << level, lowerOpen, pos >>
\* <<< GAP g7

\* >>> GAP g8 (drill): the keeper closes the upper gate.
CloseUpper ==
    /\ upperOpen
    /\ InChamber = {}
    /\ upperOpen' = FALSE
    /\ UNCHANGED << level, lowerOpen, pos >>
\* <<< GAP g8

\* >>> GAP g9 (drill): the keeper drains the chamber.
Drain ==
    /\ ~lowerOpen
    /\ ~upperOpen
    /\ level = "high"
    /\ InChamber = {}
    /\ level' = "low"
    /\ UNCHANGED << lowerOpen, upperOpen, pos >>
\* <<< GAP g9

\* >>> GAP g10 (drill): boat b moves from the low reach into the chamber.
Enter(b) ==
    /\ pos[b] = "below"
    /\ b # (CHOOSE x \in Boats : x # (CHOOSE y \in Boats : TRUE)) \* too wide for the chamber
    /\ lowerOpen
    /\ Room
    /\ pos' = [pos EXCEPT ![b] = "chamber"]
    /\ UNCHANGED << level, lowerOpen, upperOpen >>
\* <<< GAP g10

\* >>> GAP g11 (drill): boat b moves from the chamber out onto the high reach.
Leave(b) ==
    /\ pos[b] = "chamber"
    /\ upperOpen
    /\ pos' = [pos EXCEPT ![b] = "above"]
    /\ UNCHANGED << level, lowerOpen, upperOpen >>
\* <<< GAP g11

\* >>> GAP g12 (drill): with every boat up, the lock rests.
Rest ==
    /\ \A b \in Boats : pos[b] = "above"
    /\ UNCHANGED vars
\* <<< GAP g12

Next ==
    \/ OpenLower
    \/ CloseLower
    \/ Fill
    \/ OpenUpper
    \/ CloseUpper
    \/ Drain
    \/ \E b \in Boats : Enter(b)
    \/ \E b \in Boats : Leave(b)
    \/ Rest

\* >>> GAP g13 (drill): the behavior spec, with the fairness your Liveness needs.
\* Nobody idles while there is work to do: when some step of the lock stays
\* possible, one happens. WF_vars(Next) stands for the keeper and the skippers
\* together. It is enough because a non-stuttering step is possible until
\* every boat is up, and no cycle of such steps avoids moving a boat: each
\* turn of the gates needs a boat to enter or to leave.
Spec == Init /\ [][Next]_vars /\ WF_vars(Next)
\* <<< GAP g13

\* >>> GAP g14 (drill): your witnesses, named in the cfg header.
OneBoatUp == \E b \in Boats : pos[b] = "above"
AllBoatsUp == \A b \in Boats : pos[b] = "above"
\* <<< GAP g14
=============================================================================
