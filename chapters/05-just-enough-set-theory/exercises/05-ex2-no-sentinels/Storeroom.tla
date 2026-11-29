\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE Storeroom ------------------------------
(* A teammate's storeroom. Bins receive and ship one unit at a time. For the
   restock report, the teammate marks a bin that runs out with the string
   "empty" instead of the number 0. TLA+ allows it: the language has no
   types, and a function may hold any mix of values. The teammate's TypeOK
   checks only that every bin has an entry. It abstracts away item kinds,
   prices, and the ledger. *)
EXTENDS Naturals

CONSTANTS
    Bins,    \* the bins; the cfg uses the model values left and right
    Cap      \* units one bin holds; the cfg uses 2, so a bin can be partly full

VARIABLES
    qty      \* qty[b] is the number of units in bin b

vars == << qty >>

\* >>> GAP g1 (core): change TypeOK so that it says what kind of value each bin holds.
\* The teammate's TypeOK: every bin has an entry in qty.
TypeOK == DOMAIN qty = Bins                  \* GAP
\* <<< GAP g1

Init == qty = [b \in Bins |-> 0]

Receive(b) ==
    /\ qty[b] < Cap
    /\ qty' = [qty EXCEPT ![b] = @ + 1]

\* >>> GAP g2 (core): change Ship so that only numbers go into qty. The report below finds the empty bins.
Ship(b) ==
    /\ qty[b] > 0
    /\ qty' = [qty EXCEPT ![b] = IF @ = 1 THEN "empty" ELSE @ - 1]  \* GAP
\* <<< GAP g2

Next ==
    \/ \E b \in Bins : Receive(b)
    \/ \E b \in Bins : Ship(b)

Spec == Init /\ [][Next]_vars

\* The restock report: the bins with nothing left, derived from qty.
EmptyBins == {b \in Bins : qty[b] = 0}

\* Witnesses: every bin full, and a full bin next to an empty one.
AllFull == \A b \in Bins : qty[b] = Cap
FullAndEmpty == \E b, c \in Bins : qty[b] = Cap /\ c \in EmptyBins
=============================================================================
