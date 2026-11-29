\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE ParkingMeterProps --------------------------
(* Your property for the parking meter gate. The grader checks Safety on your spec,
   on the reference spec, and on every mutant. *)
EXTENDS ParkingMeter

\* >>> GAP g1 (gate): no ticket prints unpaid. State it in terms of the variables.
Safety == TRUE                               \* GAP
\* <<< GAP g1
=============================================================================
