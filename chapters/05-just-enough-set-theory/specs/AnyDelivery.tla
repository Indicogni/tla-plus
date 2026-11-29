\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE AnyDelivery -----------------------------
(* ChosenDelivery.tla with one change: a delivery of any size from 1 to
   MaxDelivery may arrive, written with \E. The guard still checks room
   for one unit, not for the whole delivery. It abstracts away the ledger,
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

\* "Some delivery arrives": every size from 1 to MaxDelivery is possible.
Deliver(b) ==
    \E n \in 1..MaxDelivery :
        /\ qty[b] < Cap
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
