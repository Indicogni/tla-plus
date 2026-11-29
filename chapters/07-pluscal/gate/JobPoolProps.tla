\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE JobPoolProps ----------------------------
(* Your property for the job pool gate. The grader checks Safety on your
   spec, on the reference spec, and on every mutant. *)
EXTENDS JobPool

\* >>> GAP g1 (gate): the pool never holds more than Capacity jobs, and every job that has been handed in is in exactly one place. State it over pool, submitted, done and job.
Safety == TRUE                               \* GAP
\* <<< GAP g1
=============================================================================
