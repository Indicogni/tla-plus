\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE RunawayTotal ----------------------------
(* InventoryLedger.tla with one mistake in Total: the recursive call gets
   the same set again instead of the set without b, so the recursion never
   reaches the empty set. Used in lesson 05-04 and its Warm-up. *)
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

\* The mistake: S never shrinks, so Total calls itself forever.
RECURSIVE Total(_)
Total(S) ==
    IF S = {} THEN 0
    ELSE LET b == CHOOSE x \in S : TRUE
         IN  qty[b] + Total(S)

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
