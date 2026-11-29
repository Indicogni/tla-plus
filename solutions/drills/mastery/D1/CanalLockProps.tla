\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE CanalLockProps -----------------------------
(* Your properties for drill D1. The grader checks them on your spec, on the
   reference spec, and on every mutant. *)
EXTENDS CanalLock

\* >>> GAP g1 (drill): the waterway authority's safety rules, as one state predicate.
Safety ==
    /\ ~(lowerOpen /\ upperOpen)
    /\ lowerOpen => level = "low"
    /\ upperOpen => level = "high"
    /\ Cardinality({b \in Boats : pos[b] = "chamber"}) <= Capacity
\* <<< GAP g1

\* >>> GAP g2 (drill): every boat gets up.
Liveness == <>(\A b \in Boats : pos[b] = "above")
\* <<< GAP g2

\* For your own runs of CanalLockProps.live.cfg: a witness written over the
\* variables, so that the check needs your spec to get every boat up.
MorningDone == \A b \in Boats : pos[b] = "above"
=============================================================================
