\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE PrinterArbiterProps -------------------------
(* Your properties for the printer gate. The grader checks Safety and Liveness
   on your spec, on the reference spec, and on every mutant. *)
EXTENDS PrinterArbiter

\* >>> GAP g1 (gate): desks are served strictly in turn. State it in terms of the variables.
Safety == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (gate): every queued job eventually prints.
Liveness == TRUE                             \* GAP
\* <<< GAP g2
=============================================================================
