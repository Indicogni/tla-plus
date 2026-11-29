\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE StuckLift -------------------------------
(* Evidence for transfer probe 1 of CP1: the same variables and initial
   state as Lift, and one action that leaves everything as it is. The cfg
   checks Lift's Spec as a property of this module. *)
EXTENDS Naturals

CONSTANT Top \* the top floor; the cfg uses 2, as for Lift

VARIABLES floor, doors

vars == << floor, doors >>

L == INSTANCE Lift

Init ==
    /\ floor = 0
    /\ doors = "shut"

\* The only action: every variable keeps its value.
Stay == UNCHANGED vars

Next == Stay

Spec == Init /\ [][Next]_vars

\* Lift's whole spec, as a formula about this module's behaviors.
LiftSpec == L!Spec
=============================================================================
