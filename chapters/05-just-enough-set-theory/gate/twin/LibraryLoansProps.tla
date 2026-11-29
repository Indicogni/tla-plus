\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE LibraryLoansProps --------------------------
(* Your property for the library gate. The grader checks Safety on the
   reference spec and on every mutant; its hidden checks cover your spec. *)
EXTENDS LibraryLoans

\* >>> GAP g1 (gate): every rule in the README that a single state can break, over shelf and loans.
Safety == TRUE                               \* GAP
\* <<< GAP g1
=============================================================================
