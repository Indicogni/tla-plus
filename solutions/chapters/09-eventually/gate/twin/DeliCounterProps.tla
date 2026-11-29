\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE DeliCounterProps --------------------------
(* Your properties for the deli counter gate. The grader checks Safety and Liveness
   on the reference spec and on every mutant. *)
EXTENDS DeliCounter

\* >>> GAP g1 (gate): no window is ever open with no clerk behind it. State it in terms of the variables.
Safety == \A s \in Places : window[s] = "open" => s = clerk
\* <<< GAP g1

\* >>> GAP g2 (gate): every ticket is served: the window at that station opens, sooner or later.
Liveness == \A s \in Places : (s \in tickets) ~> (window[s] = "open")
\* <<< GAP g2
=============================================================================
