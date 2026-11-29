\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE ClassifyTill ------------------------------
(* Evidence for classify item 7 of CP3. The café's till shows the last item
   sold, and keeps nothing else. The teammate's mapping reads the audit's
   set of items sold off that one variable. Abstracted away: prices,
   quantities, and time. *)

Items == {"tea", "cake"}
None == "none" \* nothing sold yet

VARIABLE last \* the last item sold, or None

TypeOK == last \in Items \cup {None}

Init == last = None

Sell(i) == last' = i

Next == \E i \in Items : Sell(i)

Spec == Init /\ [][Next]_last

\* The teammate's mapping: the audit's set is the last item, or nothing.
Shadow == IF last = None THEN {} ELSE {last}

Receipts == INSTANCE ClassifyReceipts WITH sold <- Shadow

\* The step half of Receipts!Spec, under a name TLC can report.
ReceiptsStep == [][Receipts!Next]_Shadow
=============================================================================
