\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE JobPoolProps ----------------------------
(* Your property for the job pool gate. The grader checks Safety on your
   spec, on the reference spec, and on every mutant. *)
EXTENDS JobPool

\* >>> GAP g1 (gate): the pool never holds more than Capacity jobs, and every job that has been handed in is in exactly one place. State it over pool, submitted, done and job.
Safety ==
    /\ Cardinality(pool) <= Capacity
    /\ \A j \in submitted :
           Cardinality({w \in Workers : job[w] = j})
             + (IF j \in pool THEN 1 ELSE 0)
             + (IF j \in done THEN 1 ELSE 0) = 1
\* <<< GAP g1
=============================================================================
