\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE Sauna --------------------------------
(* A small sauna at a swimming pool. A guest goes in if there is room and
   comes out when they have had enough. The door counts nobody: the rule is
   kept by each guest looking at who is inside. It abstracts away the heat,
   the towels and how long anyone stays. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Guests, \* the guests; the cfg uses {g1, g2, g3}, model values
    Seats   \* the bench seats; the cfg uses 2, fewer than the guests

VARIABLES
    where   \* where[g]: "pool" or "sauna"

vars == << where >>

TypeOK == where \in [Guests -> {"pool", "sauna"}]

Init == where = [g \in Guests |-> "pool"]

\* >>> GAP g1 (core): the set of guests in the sauna right now.
Inside == {}                                 \* GAP
\* <<< GAP g1

Enter(g) ==
    /\ where[g] = "pool"
    /\ Cardinality(Inside) < Seats
    /\ where' = [where EXCEPT ![g] = "sauna"]

Leave(g) ==
    /\ where[g] = "sauna"
    /\ where' = [where EXCEPT ![g] = "pool"]

Next ==
    \/ \E g \in Guests : Enter(g)
    \/ \E g \in Guests : Leave(g)

Spec == Init /\ [][Next]_vars

\* The bench rule, written without Inside, so a wrong Inside cannot hide here:
\* no group of guests all in the sauna is bigger than the bench.
NotOvercrowded ==
    \A group \in SUBSET Guests :
        (\A g \in group : where[g] = "sauna") => Cardinality(group) <= Seats

\* Witness: the bench is full.
BenchFull ==
    \E group \in SUBSET Guests :
        /\ Cardinality(group) = Seats
        /\ \A g \in group : where[g] = "sauna"
=============================================================================
