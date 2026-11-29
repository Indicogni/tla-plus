\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GarageFixed ------------------------------
(* The garage with the guard the review asked for: only a car that is
   inside can leave. Used only to show that your Claim encodes the claimed
   trace: here the trace must get stuck. *)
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
    /\ c \in inside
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
