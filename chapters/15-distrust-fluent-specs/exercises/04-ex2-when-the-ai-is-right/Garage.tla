\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE Garage --------------------------------
(* A garage barrier with a count of cars inside, as a teammate wrote it.
   A car enters through the barrier and later leaves through it; the count
   drives the "FULL" sign. It abstracts away payment and parking spaces. *)
EXTENDS Integers, FiniteSets

CONSTANT Cars           \* the cfgs use {c1, c2}

VARIABLES
    inside,             \* cars inside the garage
    count               \* the count behind the sign

vars == << inside, count >>

Enter(c) ==
    /\ c \notin inside
    /\ inside' = inside \cup {c}
    /\ count' = count + 1

Leave(c) ==
    /\ c \in Cars
    /\ inside' = inside \ {c}
    /\ count' = count - 1

Init ==
    /\ inside = {}
    /\ count = 0

Next ==
    \/ \E c \in Cars : Enter(c)
    \/ \E c \in Cars : Leave(c)

Spec == Init /\ [][Next]_vars

\* The sign's count is the number of cars inside.
CountMatches == count = Cardinality(inside)
=============================================================================
