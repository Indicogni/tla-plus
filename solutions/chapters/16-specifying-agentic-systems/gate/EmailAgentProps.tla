\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE EmailAgentProps --------------------------
(* Your properties for the email agent gate. The grader checks them on your
   spec, on the reference spec, and on every mutant. *)
EXTENDS EmailAgent

\* >>> GAP g1 (gate): the user's two safety requirements, as one state predicate.
Safety ==
    /\ delivered <= 1
    /\ delivered > 0 => approved
\* <<< GAP g1

\* >>> GAP g2 (gate): the agent does not hang forever.
Liveness == <>(agent \in {"done", "gaveup"})
\* <<< GAP g2
=============================================================================
