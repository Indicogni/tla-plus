\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE WarehouseProps ----------------------------
(* Your property set for the warehouse, written from a blank page. The checks
   run Safety on the real warehouse and on five hand mutants. You may use the
   invariants defined in Warehouse.tla, but they are not enough. *)
EXTENDS Warehouse

\* >>> GAP g1 (stretch): Safety, a state predicate (a conjunction is fine), true of the real warehouse and false of every mutant.
Safety ==
    \* No order holds a unit the shelf did not have.
    /\ NeverOversold
    \* Units are neither made nor lost: each is on the shelf or with one order.
    /\ shelf + Cardinality(Holding) = Stock
    \* The bench holds exactly the order being packed, and nothing else.
    /\ \A o \in Orders : state[o] = "packing" <=> bench = o
\* <<< GAP g1
=============================================================================
