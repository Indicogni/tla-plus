\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ClassifyReceipts ----------------------------
(* Evidence for classify item 7 of CP3: a café's audit promise. sold is the
   set of every item sold so far, and a sale adds one item to it. Abstracted
   away: prices, quantities, and time. *)

Items == {"tea", "cake"}

VARIABLE sold \* every item sold so far

Init == sold = {}

Sell(i) == sold' = sold \cup {i}

Next == \E i \in Items : Sell(i)

Spec == Init /\ [][Next]_sold
=============================================================================
