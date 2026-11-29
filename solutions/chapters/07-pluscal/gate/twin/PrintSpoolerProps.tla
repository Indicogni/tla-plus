\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE PrintSpoolerProps --------------------------
(* Your property for the print spooler gate. The grader checks Safety on
   your spec, on the reference spec, and on every mutant. *)
EXTENDS PrintSpooler

\* >>> GAP g1 (gate): the tray never holds more than Slots documents, and every queued document is in exactly one place. State it over tray, spooled, printed and doc.
Safety ==
    /\ Cardinality(tray) <= Slots
    /\ \A d \in spooled :
           Cardinality({p \in Printers : doc[p] = d})
             + (IF d \in tray THEN 1 ELSE 0)
             + (IF d \in printed THEN 1 ELSE 0) = 1
\* <<< GAP g1
=============================================================================
