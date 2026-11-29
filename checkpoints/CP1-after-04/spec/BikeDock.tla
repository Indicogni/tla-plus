\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE BikeDock -------------------------------
(* One bike-share station: a row of slots, the riders out on its bikes, a
   repair shed, and a sign that tells passers-by whether a bike is waiting.
   It abstracts away which bike is which, payment, other stations, and time:
   only how many bikes are where matters here. *)
EXTENDS Naturals

CONSTANTS
    Slots,  \* slots at the station; the grader uses 2, so the dock can be
            \* full while a rider waits to return a bike
    Fleet   \* bikes that belong to the station; the grader uses 3, one more
            \* than the slots, so a spare starts in the shed

ASSUME Slots > 0 /\ Fleet >= Slots

VARIABLES
    docked, \* bikes standing in slots
    riding, \* bikes out with riders
    shed,   \* bikes in the repair shed
    sign    \* what the sign says: "bikes" or "empty"

vars == << docked, riding, shed, sign >>

TypeOK ==
    /\ docked \in 0..Slots
    /\ riding \in 0..Fleet
    /\ shed \in 0..Fleet
    /\ sign \in {"bikes", "empty"}

\* >>> GAP g1 (checkpoint): the station opens with every slot filled; the bikes left over wait in the shed.
Init == FALSE                                \* GAP
\* <<< GAP g1

\* >>> GAP g2 (checkpoint): a rider takes a bike from a slot.
Rent ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g2

\* >>> GAP g3 (checkpoint): a rider puts a bike back into a free slot.
Return ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g3

\* >>> GAP g4 (checkpoint): a rider with a broken bike leaves it at the shed instead of a slot.
ReportBroken ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g4

\* >>> GAP g5 (checkpoint): the mechanic puts a mended bike from the shed into a free slot.
Repair ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g5

\* >>> GAP g6 (checkpoint): the next-state relation, and the spec in the shape of every spec.
Next == FALSE                                \* GAP

Spec == Init                                 \* GAP
\* <<< GAP g6

\* The witness your cfg must reach: the spare has left the shed and a rider is out.
SpareInUse == shed = 0 /\ riding > 0
=============================================================================
