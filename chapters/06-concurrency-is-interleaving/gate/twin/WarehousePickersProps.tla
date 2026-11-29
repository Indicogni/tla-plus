\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE WarehousePickersProps -------------------------
(* Your property for the warehouse pickers gate. The grader checks Safety on
   your spec, on the reference spec, and on every mutant. *)
EXTENDS WarehousePickers

\* >>> GAP g1 (gate): the warehouse never picks a unit the bin does not have. State it in terms of the variables.
Safety == TRUE                               \* GAP
\* <<< GAP g1
=============================================================================
