\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE NotifierProps -----------------------------
(* Your property for the gate. The grader checks Safety on your spec, on the
   reference spec, and on every mutant. *)
EXTENDS Notifier

\* >>> GAP g1 (gate): no notification is ever displayed twice, and the server never stops resending one the phone has not displayed. State it in terms of the variables.
Safety ==
    \A n \in Notes :
        /\ shown[n] <= 1
        /\ n \notin unacked => shown[n] = 1
\* <<< GAP g1
=============================================================================
