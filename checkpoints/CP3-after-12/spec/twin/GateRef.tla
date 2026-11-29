\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE GateRef --------------------------------
(* A command as the operations manual describes it: it is issued, the craft
   carries it out, the station confirms it, one step at a time and in that
   order. No radio, no repeats. This file is supplied: do not change it. *)

VARIABLE command    \* "none", "issued", "executed" or "confirmed"

Init == command = "none"

Send ==
    /\ command = "none"
    /\ command' = "issued"

CarryOut ==
    /\ command = "issued"
    /\ command' = "executed"

Report ==
    /\ command = "executed"
    /\ command' = "confirmed"

Next ==
    \/ Send
    \/ CarryOut
    \/ Report

Spec == Init /\ [][Next]_command

\* A manual step, or a step that leaves the manual where it was: what
\* Spec's [][Next]_command allows of every step.
StepOrStutter == [Next]_command

\* The manual's promise: an issued command is confirmed sooner or later.
Liveness == (command \in {"issued", "executed"}) ~> (command = "confirmed")
=============================================================================
