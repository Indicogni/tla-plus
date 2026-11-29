\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE PrintSpoolerProps --------------------------
(* Your property for the print spooler gate. The grader checks Safety on
   your spec, on the reference spec, and on every mutant. *)
EXTENDS PrintSpooler

\* >>> GAP g1 (gate): the tray never holds more than Slots documents, and every queued document is in exactly one place. State it over tray, spooled, printed and doc.
Safety == TRUE                               \* GAP
\* <<< GAP g1
=============================================================================
