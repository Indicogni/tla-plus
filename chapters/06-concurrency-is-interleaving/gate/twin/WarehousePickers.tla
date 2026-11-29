\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE WarehousePickers ---------------------------
(* Two warehouse pickers share one bin of a product. A picker takes the
   bin's lock, looks whether a unit is left, picks one if so, and gives the
   lock back; then starts on the next order. Each line of the pickers' code
   is one step, with a program counter written by hand. Abstracted away:
   the product itself, orders, packing, restocking and the robots' paths. *)
EXTENDS Naturals

CONSTANTS
    Pickers,  \* the pickers; the grader uses {p1, p2}, the fewest that race
    Units     \* units in the bin at the start; your cfg uses 2, so the
              \* last unit can be fought over after one has gone (hidden: 3)

VARIABLES
    stock,   \* units still in the bin
    picked,  \* units taken out for orders so far
    locked,  \* TRUE while some picker holds the bin's lock
    pc       \* pc[p]: "idle", "look", "pick" or "unlock"

vars == << stock, picked, locked, pc >>

\* >>> GAP g1 (gate): what kind of value each variable holds.
TypeOK == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (gate): every unit in the bin, none picked, the lock free, every picker idle.
Init == FALSE                                \* GAP
\* <<< GAP g2

\* >>> GAP g3 (gate): an idle picker takes the lock, if it is free, and goes on to "look".
Lock(p) == FALSE                          \* GAP
\* <<< GAP g3

\* >>> GAP g4 (gate): holding the lock, look in the bin: a unit left means "pick", none means "unlock".
Look(p) == FALSE                            \* GAP
\* <<< GAP g4

\* >>> GAP g5 (gate): take one unit out of the bin for the order; then "unlock".
Pick(p) == FALSE                             \* GAP
\* <<< GAP g5

\* >>> GAP g6 (gate): give the lock back and go back to "idle" for the next order.
Unlock(p) == FALSE                          \* GAP
\* <<< GAP g6

Next ==
    \E p \in Pickers :
        \/ Lock(p)
        \/ Look(p)
        \/ Pick(p)
        \/ Unlock(p)

Spec == Init /\ [][Next]_vars

\* The witness your cfg must reach: every unit has been picked.
ShelfEmptied == picked = Units
=============================================================================
