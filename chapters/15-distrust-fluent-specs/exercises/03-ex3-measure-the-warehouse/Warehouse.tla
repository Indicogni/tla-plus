\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE Warehouse ------------------------------
(* A small warehouse that sells from stock, for the 15-03 Stretch. An order
   reserves one unit from the shelf, waits for the one packing bench, is
   packed, and ships. A reservation can lapse before packing starts: the unit
   goes back on the shelf and the order waits again. An open order can be
   cancelled. The course's invariants are below; they are not enough. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Orders,     \* order ids; each order wants one unit
    Stock,      \* units on the shelf when the day starts
    NoOrder     \* a model value: the bench is free

VARIABLES
    shelf,      \* units on the shelf now
    state,      \* state[o]: "open", "held", "packing", "packed", "shipped"
                \* or "cancelled"
    bench       \* the order on the packing bench, or NoOrder

vars == << shelf, state, bench >>

States == {"open", "held", "packing", "packed", "shipped", "cancelled"}

TypeOK ==
    /\ shelf \in 0..Stock
    /\ state \in [Orders -> States]
    /\ bench \in Orders \cup {NoOrder}

Init ==
    /\ shelf = Stock
    /\ state = [o \in Orders |-> "open"]
    /\ bench = NoOrder

\* An open order reserves one unit from the shelf.
Reserve(o) ==
    /\ state[o] = "open"
    /\ shelf > 0
    /\ shelf' = shelf - 1
    /\ state' = [state EXCEPT ![o] = "held"]
    /\ UNCHANGED bench

\* The reservation lapses before packing starts: the unit goes back.
Lapse(o) ==
    /\ state[o] = "held"
    /\ shelf' = shelf + 1
    /\ state' = [state EXCEPT ![o] = "open"]
    /\ UNCHANGED bench

\* A held order takes the packing bench, if nobody is on it.
StartPack(o) ==
    /\ state[o] = "held"
    /\ bench = NoOrder
    /\ bench' = o
    /\ state' = [state EXCEPT ![o] = "packing"]
    /\ UNCHANGED shelf

\* The box is sealed and the bench is free again.
FinishPack(o) ==
    /\ bench = o
    /\ bench' = NoOrder
    /\ state' = [state EXCEPT ![o] = "packed"]
    /\ UNCHANGED shelf

\* A packed order leaves on the truck.
Ship(o) ==
    /\ state[o] = "packed"
    /\ state' = [state EXCEPT ![o] = "shipped"]
    /\ UNCHANGED << shelf, bench >>

\* An open order is cancelled. It holds no unit, so the shelf is untouched.
Cancel(o) ==
    /\ state[o] = "open"
    /\ state' = [state EXCEPT ![o] = "cancelled"]
    /\ UNCHANGED << shelf, bench >>

\* Every order has shipped or been cancelled: the day is over.
Settled == \A o \in Orders : state[o] \in {"shipped", "cancelled"}

\* The day ends here on purpose, so the spec says so with a step that
\* changes nothing, instead of turning off TLC's deadlock check.
Finished ==
    /\ Settled
    /\ UNCHANGED vars

Next ==
    \/ \E o \in Orders : Reserve(o)
    \/ \E o \in Orders : Lapse(o)
    \/ \E o \in Orders : StartPack(o)
    \/ \E o \in Orders : FinishPack(o)
    \/ \E o \in Orders : Ship(o)
    \/ \E o \in Orders : Cancel(o)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The orders that have a unit: reserved, on the bench, boxed or gone.
Holding == {o \in Orders : state[o] \in {"held", "packing", "packed", "shipped"}}

\* The course's invariants. Some hand mutants get past both.
NeverOversold == Cardinality(Holding) <= Stock
OnePacking ==
    \A o1, o2 \in Orders : state[o1] = "packing" /\ state[o2] = "packing" => o1 = o2

\* Witness: every unit the warehouse had has left on the truck.
TruckFull == Cardinality({o \in Orders : state[o] = "shipped"}) = Stock
=============================================================================
