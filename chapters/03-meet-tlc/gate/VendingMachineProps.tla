\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------ MODULE VendingMachineProps -------------------------
(* Your property for the vending machine gate. The grader checks Safety on your spec,
   on the reference spec, and on every mutant. *)
EXTENDS VendingMachine

\* >>> GAP g1 (gate): no item leaves the machine unpaid. State it in terms of the variables.
Safety == TRUE                               \* GAP
\* <<< GAP g1
=============================================================================
