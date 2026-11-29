\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE ChosenDelivery ---------------------------
(* A teammate's storeroom where a delivery brings between 1 and MaxDelivery
   units. Two mistakes: the guard checks room for one unit, not for the
   whole delivery, and the delivery size is written with CHOOSE, which
   picks one size and always the same one. It abstracts away the ledger,
   item kinds and prices. *)
EXTENDS Naturals

CONSTANTS
    Bins,        \* the bins; the cfg uses the model values left and right
    Cap,         \* units one bin holds; the cfg uses 3
    MaxDelivery  \* the largest delivery; the cfg uses 2, so a delivery can
                 \* be too big for the room left in a bin

VARIABLES
    qty          \* qty[b] is the number of units in bin b

vars == << qty >>

TypeOK == qty \in [Bins -> Nat]

Init == qty = [b \in Bins |-> 0]

\* "Some delivery arrives." The teammate wrote the size with CHOOSE.
Deliver(b) ==
    LET n == CHOOSE k \in 1..MaxDelivery : TRUE
    IN  /\ qty[b] < Cap
        /\ qty' = [qty EXCEPT ![b] = @ + n]

Ship(b) ==
    /\ qty[b] > 0
    /\ qty' = [qty EXCEPT ![b] = @ - 1]

Next ==
    \/ \E b \in Bins : Deliver(b)
    \/ \E b \in Bins : Ship(b)

Spec == Init /\ [][Next]_vars

\* The requirement: no bin ever holds more than it can.
WithinCapacity == \A b \in Bins : qty[b] <= Cap

\* Witness: some bin is full.
BinFull == \E b \in Bins : qty[b] = Cap
=============================================================================
