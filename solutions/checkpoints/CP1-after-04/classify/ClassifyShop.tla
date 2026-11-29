\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE ClassifyShop ------------------------------
(* Evidence for classify item 4 of CP1: the owner's rule folded into TypeOK,
   and a Sell that forgets to lower the stock. TLC checks every formula on an
   INVARIANT line the same way, whatever its name. Abstracted away: prices,
   customers, and which item is sold. *)
EXTENDS Naturals

CONSTANT Stock \* items at opening; the cfg uses 2, enough for one bad sale

VARIABLES stock, sold

vars == << stock, sold >>

\* Item 4, word for word: a type invariant with the owner's rule inside it.
TypeOK == stock \in Nat /\ sold \in Nat /\ stock + sold = Stock

Init ==
    /\ stock = Stock
    /\ sold = 0

\* The bug: the sale is recorded, and the stock count is left as it was.
Sell ==
    /\ stock > 0
    /\ sold' = sold + 1
    /\ UNCHANGED stock

Next == Sell

Spec == Init /\ [][Next]_vars
=============================================================================
