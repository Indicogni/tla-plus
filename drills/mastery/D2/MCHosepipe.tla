\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCHosepipe ------------------------------
(* The course's check that your fairness does not assume too much. CeilingSpec
   is the most the allotment gives you: strong fairness on the four routine
   steps, and nothing at all about wanting water or giving up. MCHosepipe.cfg
   checks that every behavior of CeilingSpec satisfies your Spec. If one does
   not, your Spec rules out a morning the allotment allows, such as one on
   which nobody wants to water. Leave this file as it is. *)
EXTENDS Hosepipe

CeilingSpec ==
    /\ Init
    /\ [][Next]_vars
    /\ \A p \in Plots : SF_vars(WheelOn(p))
    /\ \A p \in Plots : SF_vars(Collect(p))
    /\ \A p \in Plots : SF_vars(Water(p))
    /\ \A p \in Plots : SF_vars(Done(p))
=============================================================================
