\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE MCFerry --------------------------------
(* The course's check of your SideRule. It runs a ferry that can slip its
   moorings and drift, empty, to the other bank. That ferry changes banks
   without crossing, so a SideRule that states the harbour master's rule
   must catch it. Leave this file as it is. *)
EXTENDS Ferry

\* The empty ferry drifts across on the current.
Drift ==
    /\ cars = 0
    /\ side' = IF side = "north" THEN "south" ELSE "north"
    /\ UNCHANGED cars

DriftNext ==
    \/ Next
    \/ Drift

DriftSpec == Init /\ [][DriftNext]_vars
=============================================================================
