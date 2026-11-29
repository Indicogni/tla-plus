\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE PrinterArbiterProps -------------------------
(* Your properties for the printer gate. The grader checks Safety and Liveness
   on your spec, on the reference spec, and on every mutant. *)
EXTENDS PrinterArbiter

\* >>> GAP g1 (gate): desks are served strictly in turn. State it in terms of the variables.
Safety == printing # 0 => printing = turn
\* <<< GAP g1

\* >>> GAP g2 (gate): every queued job eventually prints.
Liveness == \A c \in Clients : (c \in waiting) ~> (printing = c)
\* <<< GAP g2
=============================================================================
