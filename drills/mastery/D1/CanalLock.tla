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
\* Write any helpers here, then delete this line.  \* GAP
\* <<< GAP g1

\* >>> GAP g2 (drill): the type of every variable.
TypeOK == TRUE                               \* GAP
\* <<< GAP g2

\* >>> GAP g3 (drill): the morning: chamber low, both gates shut, every boat below.
Init == FALSE                                \* GAP
\* <<< GAP g3

\* >>> GAP g4 (drill): the keeper opens the lower gate.
OpenLower ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g4

\* >>> GAP g5 (drill): the keeper closes the lower gate.
CloseLower ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g5

\* >>> GAP g6 (drill): the keeper fills the chamber.
Fill ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g6

\* >>> GAP g7 (drill): the keeper opens the upper gate.
OpenUpper ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g7

\* >>> GAP g8 (drill): the keeper closes the upper gate.
CloseUpper ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g8

\* >>> GAP g9 (drill): the keeper drains the chamber.
Drain ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g9

\* >>> GAP g10 (drill): boat b moves from the low reach into the chamber.
Enter(b) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g10

\* >>> GAP g11 (drill): boat b moves from the chamber out onto the high reach.
Leave(b) ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g11

\* >>> GAP g12 (drill): with every boat up, the lock rests.
Rest ==
    /\ FALSE                                 \* GAP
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
Spec == Init /\ [][Next]_vars                \* GAP
\* <<< GAP g13

\* >>> GAP g14 (drill): your witnesses, named in the cfg header.
OneBoatUp == FALSE                           \* GAP
AllBoatsUp == FALSE                          \* GAP
\* <<< GAP g14
=============================================================================
