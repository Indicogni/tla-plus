\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE ChargingStationProps -------------------------
(* Your properties for the charging gate. The grader checks Safety and
   Liveness on your spec, on the reference spec, and on every mutant. *)
EXTENDS ChargingStation

\* >>> GAP g1 (gate): cars are served strictly in turn. State it in terms of the variables.
Safety == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (gate): every car that asks eventually charges.
Liveness == TRUE                             \* GAP
\* <<< GAP g2
=============================================================================
