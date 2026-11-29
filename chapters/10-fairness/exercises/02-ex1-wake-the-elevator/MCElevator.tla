\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCElevator ------------------------------
(* The course's check of your fairness. CeilingSpec is the most you may
   assume here: strong fairness on every one of the car's actions, and
   nothing at all about the people who press buttons. MCElevator.cfg checks
   that every behavior of CeilingSpec satisfies your LiveSpec, so your
   fairness may not ask for more than that. Leave this file as it is. *)
EXTENDS Elevator

CeilingSpec ==
    /\ Spec
    /\ SF_vars(Move)
    /\ SF_vars(Turn)
    /\ SF_vars(Open)
    /\ SF_vars(Close)
=============================================================================
