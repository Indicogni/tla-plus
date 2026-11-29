\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE OdometerProps ----------------------------
(* Your property for the odometer twin. The grader checks Safety on your spec,
   on the reference spec, and on every mutant. *)
EXTENDS Odometer

\* >>> GAP g1 (twin): the odometer changes only when the car is driven.
Safety == TRUE                               \* GAP
\* <<< GAP g1
=============================================================================
