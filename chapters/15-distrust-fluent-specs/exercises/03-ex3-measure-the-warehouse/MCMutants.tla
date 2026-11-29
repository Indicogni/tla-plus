\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCMutants ------------------------------
(* The course's five hand mutants of Warehouse, for judging the Safety you
   write in WarehouseProps.tla. Each mutant changes one action in one
   realistic way. MCMutants.a.cfg to MCMutants.e.cfg check Safety on one
   mutant each, where it must fail. Leave this file and its cfgs as they are. *)
EXTENDS WarehouseProps

\* Mutant a: an order can reserve a unit when the shelf is empty.
ReserveA(o) ==
    /\ state[o] = "open"
    /\ shelf' = shelf - 1
    /\ state' = [state EXCEPT ![o] = "held"]
    /\ UNCHANGED bench

\* Mutant b: a lapsed reservation forgets to put the unit back.
LapseB(o) ==
    /\ state[o] = "held"
    /\ state' = [state EXCEPT ![o] = "open"]
    /\ UNCHANGED << shelf, bench >>

\* Mutant c: a held order takes the bench without checking that it is free.
StartPackC(o) ==
    /\ state[o] = "held"
    /\ bench' = o
    /\ state' = [state EXCEPT ![o] = "packing"]
    /\ UNCHANGED shelf

\* Mutant d: the box is sealed, and nobody frees the bench.
FinishPackD(o) ==
    /\ bench = o
    /\ state' = [state EXCEPT ![o] = "packed"]
    /\ UNCHANGED << shelf, bench >>

\* Mutant e: shipping an order puts its unit back on the shelf.
ShipE(o) ==
    /\ state[o] = "packed"
    /\ shelf' = shelf + 1
    /\ state' = [state EXCEPT ![o] = "shipped"]
    /\ UNCHANGED bench

NextA ==
    \/ \E o \in Orders : ReserveA(o)
    \/ \E o \in Orders : Lapse(o)
    \/ \E o \in Orders : StartPack(o)
    \/ \E o \in Orders : FinishPack(o)
    \/ \E o \in Orders : Ship(o)
    \/ \E o \in Orders : Cancel(o)
    \/ Finished

NextB ==
    \/ \E o \in Orders : Reserve(o)
    \/ \E o \in Orders : LapseB(o)
    \/ \E o \in Orders : StartPack(o)
    \/ \E o \in Orders : FinishPack(o)
    \/ \E o \in Orders : Ship(o)
    \/ \E o \in Orders : Cancel(o)
    \/ Finished

NextC ==
    \/ \E o \in Orders : Reserve(o)
    \/ \E o \in Orders : Lapse(o)
    \/ \E o \in Orders : StartPackC(o)
    \/ \E o \in Orders : FinishPack(o)
    \/ \E o \in Orders : Ship(o)
    \/ \E o \in Orders : Cancel(o)
    \/ Finished

NextD ==
    \/ \E o \in Orders : Reserve(o)
    \/ \E o \in Orders : Lapse(o)
    \/ \E o \in Orders : StartPack(o)
    \/ \E o \in Orders : FinishPackD(o)
    \/ \E o \in Orders : Ship(o)
    \/ \E o \in Orders : Cancel(o)
    \/ Finished

NextE ==
    \/ \E o \in Orders : Reserve(o)
    \/ \E o \in Orders : Lapse(o)
    \/ \E o \in Orders : StartPack(o)
    \/ \E o \in Orders : FinishPack(o)
    \/ \E o \in Orders : ShipE(o)
    \/ \E o \in Orders : Cancel(o)
    \/ Finished

SpecA == Init /\ [][NextA]_vars
SpecB == Init /\ [][NextB]_vars
SpecC == Init /\ [][NextC]_vars
SpecD == Init /\ [][NextD]_vars
SpecE == Init /\ [][NextE]_vars
=============================================================================
