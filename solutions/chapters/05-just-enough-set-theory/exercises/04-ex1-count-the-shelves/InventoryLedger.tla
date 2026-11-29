\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE InventoryLedger ---------------------------
(* A storeroom with a few bins and a ledger. Every delivery and shipment
   moves one unit and updates the ledger's running total; the requirement is
   that the ledger matches what is on the shelves. It abstracts away item
   kinds, prices, and who does the counting. *)
EXTENDS Naturals

CONSTANTS
    Bins,    \* the bins; the cfg uses the model values left and right
    Cap      \* units one bin holds; the cfg uses 2, so a bin can be partly full

VARIABLES
    qty,     \* qty[b] is the number of units in bin b
    ledger   \* the ledger's running total of units in the storeroom

vars == << qty, ledger >>

TypeOK ==
    /\ qty \in [Bins -> 0..Cap]
    /\ ledger \in Nat

\* The units on the shelves of the bins in S. Recursive: take any bin out
\* of S, count it, and add the count of the rest. CHOOSE picks the bin, and
\* any bin gives the same sum, so its determinism does no harm here.
RECURSIVE Total(_)
Total(S) ==
    IF S = {} THEN 0
\* >>> GAP g1 (warm-up): otherwise, pick any bin b of S with CHOOSE, and add qty[b] to the Total of the other bins of S.
    ELSE LET b == CHOOSE x \in S : TRUE
         IN  qty[b] + Total(S \ {b})
\* <<< GAP g1

Init ==
    /\ qty = [b \in Bins |-> 0]
    /\ ledger = 0

Receive(b) ==
    /\ qty[b] < Cap
    /\ qty' = [qty EXCEPT ![b] = @ + 1]
    /\ ledger' = ledger + 1

Ship(b) ==
    /\ qty[b] > 0
    /\ qty' = [qty EXCEPT ![b] = @ - 1]
    /\ ledger' = ledger - 1

Next ==
    \/ \E b \in Bins : Receive(b)
    \/ \E b \in Bins : Ship(b)

Spec == Init /\ [][Next]_vars

\* The requirement: the books match the shelves.
LedgerMatches == ledger = Total(Bins)

\* Witness: the whole storeroom is full.
AllFull == \A b \in Bins : qty[b] = Cap
=============================================================================
