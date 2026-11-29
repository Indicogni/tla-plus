\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE TicketAgentProps --------------------------
(* Your properties for the ticket bot gate. The grader checks them on your
   spec, on the reference spec, and on every mutant. *)
EXTENDS TicketAgent

\* >>> GAP g1 (gate): the on-call team's two safety requirements, as one state predicate.
Safety == TRUE                              \* GAP
\* <<< GAP g1

\* >>> GAP g2 (gate): the bot does not hang forever.
Liveness == TRUE                            \* GAP
\* <<< GAP g2
=============================================================================
