\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE ClassifyTillHistory ---------------------------
(* Evidence for classify item 7 of CP3. The till with a history variable:
   hist records every item sold. Every sale updates it, and no guard and no
   other update reads it, so the till's behaviors, with hist erased, are
   exactly those of ClassifyTill. *)
EXTENDS ClassifyTill

VARIABLE hist \* history: every item sold so far. Bookkeeping only.

HInit == Init /\ hist = {}

HSell(i) == Sell(i) /\ hist' = hist \cup {i}

HNext == \E i \in Items : HSell(i)

HSpec == HInit /\ [][HNext]_<< last, hist >>

Audit == INSTANCE ClassifyReceipts WITH sold <- hist

AuditSpec == Audit!Spec

\* Witness: both items have been sold, so the audit's set really grew.
BothSold == hist = Items
=============================================================================
