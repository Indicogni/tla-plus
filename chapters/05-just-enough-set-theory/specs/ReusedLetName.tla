\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE ReusedLetName -----------------------------
(* A cut-down InventoryLedger.tla whose Receive names the units it receives
   with LET and calls them qty, a name the module already declares as a
   variable. A LET name is visible only after IN, but it must still be new:
   SANY rejects the module before TLC starts. Used in lesson 05-04. *)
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

RECURSIVE Total(_)
Total(S) ==
    IF S = {} THEN 0
    ELSE LET b == CHOOSE x \in S : TRUE
         IN  qty[b] + Total(S \ {b})

Init ==
    /\ qty = [b \in Bins |-> 0]
    /\ ledger = 0

\* The LET reuses the name of a declared variable.
Receive(b) ==
    LET qty == 1
    IN  /\ ledger' = ledger + qty
        /\ UNCHANGED qty

Next == \E b \in Bins : Receive(b)

Spec == Init /\ [][Next]_vars

LedgerMatches == ledger = Total(Bins)
=============================================================================
