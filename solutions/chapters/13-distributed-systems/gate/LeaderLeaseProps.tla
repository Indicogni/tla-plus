\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE LeaderLeaseProps -------------------------
(* Your properties for the leader lease gate. The grader checks Safety and
   Liveness on your spec, on the reference spec, and on every mutant. *)
EXTENDS LeaderLease

\* >>> GAP g1 (gate): never two leaders at once. State it in terms of the variables.
Safety ==
    \A n, m \in Nodes : (belief[n] > 0 /\ belief[m] > 0) => n = m
\* <<< GAP g1

\* >>> GAP g2 (gate): the cluster is never leaderless for good.
Liveness == []<>(\E n \in Nodes : belief[n] > 0)
\* <<< GAP g2
=============================================================================
