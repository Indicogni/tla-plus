\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE GateRef --------------------------------
(* The incident as the on-call handbook describes it: an alert opens, the
   engineer sees it, the engineer acknowledges it, one step at a time and
   in that order. No network, no retries. This file is supplied: do not
   change it. *)

VARIABLE alert  \* "quiet", "open", "seen" or "acked"

Init == alert = "quiet"

Raise ==
    /\ alert = "quiet"
    /\ alert' = "open"

Notice ==
    /\ alert = "open"
    /\ alert' = "seen"

Confirm ==
    /\ alert = "seen"
    /\ alert' = "acked"

Next ==
    \/ Raise
    \/ Notice
    \/ Confirm

Spec == Init /\ [][Next]_alert

\* A handbook step, or a step that leaves the handbook where it was: what
\* Spec's [][Next]_alert allows of every step.
StepOrStutter == [Next]_alert

\* The handbook's promise: an open alert is acknowledged sooner or later.
Liveness == (alert \in {"open", "seen"}) ~> (alert = "acked")
=============================================================================
