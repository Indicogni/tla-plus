\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE CollectorProps ----------------------------
(* Your property for the gate. The grader checks Safety on your spec, on the
   reference spec, and on every mutant. *)
EXTENDS Collector

\* >>> GAP g1 (gate): no reading is ever counted twice, and the sensor never deletes one the collector has not counted. State it in terms of the variables.
Safety ==
    \A r \in Readings :
        /\ counted[r] <= 1
        /\ r \notin outbox => counted[r] = 1
\* <<< GAP g1
=============================================================================
