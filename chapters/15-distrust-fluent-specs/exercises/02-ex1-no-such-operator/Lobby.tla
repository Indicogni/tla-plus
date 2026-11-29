\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE Lobby --------------------------------
(* A clinic's waiting room, as an assistant first wrote it. Patients arrive
   and wait outside, the receptionist admits them while there is room, and
   admitted patients leave when they are seen. It abstracts away names,
   appointments and the order of admission. *)
EXTENDS Naturals, Sequences, FiniteSets

CONSTANTS
    Patients,       \* the cfg uses {p1, p2, p3}: one more than the room holds
    Capacity        \* chairs in the room; the cfg uses 2

VARIABLES
    outside,        \* patients waiting outside
    inside,         \* patients in the waiting room
    seen            \* patients who have been seen

vars == << outside, inside, seen >>

TypeOK ==
    /\ outside \subseteq Patients
    /\ inside \subseteq Patients
    /\ seen \subseteq Patients

Init ==
    /\ outside = Patients
    /\ inside = {}
    /\ seen = {}

\* >>> GAP g1 (warm-up): admit p only while the room has a free chair. inside is a set.
Admit(p) ==
    /\ p \in outside
    /\ Len(inside) < Capacity                \* GAP
    /\ outside' = outside \ {p}
    /\ inside' = inside \cup {p}
    /\ UNCHANGED seen
\* <<< GAP g1

Leave(p) ==
    /\ p \in inside
    /\ inside' = inside \ {p}
    /\ seen' = seen \cup {p}
    /\ UNCHANGED outside

\* Everyone has been seen: the clinic closes.
Closed ==
    /\ seen = Patients
    /\ UNCHANGED vars

Next ==
    \/ \E p \in Patients : Admit(p)
    \/ \E p \in Patients : Leave(p)
    \/ Closed

Spec == Init /\ [][Next]_vars

\* The requirement: never more patients in the room than chairs.
NoStanding == Cardinality(inside) <= Capacity

\* Witness: the room is full while someone still waits outside.
FullWithQueue == Cardinality(inside) = Capacity /\ outside # {}
=============================================================================
