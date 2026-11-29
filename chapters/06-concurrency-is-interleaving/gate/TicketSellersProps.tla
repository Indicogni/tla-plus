\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE TicketSellersProps -------------------------
(* Your property for the ticket sellers gate. The grader checks Safety on
   your spec, on the reference spec, and on every mutant. *)
EXTENDS TicketSellers

\* >>> GAP g1 (gate): the box office never sells a ticket the show does not have. State it in terms of the variables.
Safety == TRUE                               \* GAP
\* <<< GAP g1
=============================================================================
