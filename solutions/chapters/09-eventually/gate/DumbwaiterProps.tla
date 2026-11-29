\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE DumbwaiterProps ---------------------------
(* Your properties for the dumbwaiter gate. The grader checks Safety and Liveness
   on the reference spec and on every mutant. *)
EXTENDS Dumbwaiter

\* >>> GAP g1 (gate): no hatch is ever open onto an empty shaft. State it in terms of the variables.
Safety == \A f \in Floors : hatch[f] = "open" => f = car
\* <<< GAP g1

\* >>> GAP g2 (gate): every call is answered: the hatch at that floor opens, sooner or later.
Liveness == \A f \in Floors : (f \in calls) ~> (hatch[f] = "open")
\* <<< GAP g2
=============================================================================
