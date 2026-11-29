\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE PagerProps ------------------------------
(* Your properties and your refinement mapping for the pager. The grader
   checks Safety and Liveness on the reference spec and on every mutant,
   and Ref!Spec and Ref!Liveness on your spec, and its hidden checks read
   your mapping too. PagerProps.live.cfg checks all of them on your spec,
   for your own runs. *)
EXTENDS Pager

\* >>> GAP g1 (checkpoint): nobody is woken without an alert, and no alert is closed without the engineer. State it over the variables.
\* The first and third conjuncts are the operator's two sentences. The
\* second, about the ack in flight, is a strengthening they do not ask for;
\* a Safety without it also passes the grader.
Safety ==
    /\ engineer = "aware" => service # "quiet"
    /\ "ack" \in net => engineer = "aware"
    /\ service = "acked" => engineer = "aware"
\* <<< GAP g1

\* >>> GAP g2 (checkpoint): every alert that fires is acknowledged sooner or later.
Liveness == (service = "paging") ~> (service = "acked")
\* <<< GAP g2

\* >>> GAP g3 (checkpoint): the mapping. Which handbook state is the incident in, read off the pager's variables?
Ref == INSTANCE GateRef WITH
    alert <- IF service = "paging"
                THEN IF engineer = "aware" THEN "seen" ELSE "open"
                ELSE service
\* <<< GAP g3

\* For your own runs of PagerProps.live.cfg, which names these three.
\* Ref!Spec comes in two halves, as in the name-cart trace, so that TLC
\* names the half that fails. HandbookInit or HandbookSteps failing: reread
\* 11-03 (mappings) and 11-04 (refinement traces, stuttering).
\* HandbookLiveness failing: reread 11-05 (fairness under refinement).
HandbookInit == Ref!Init
HandbookSteps == [][Ref!StepOrStutter]_vars
HandbookLiveness == Ref!Liveness
=============================================================================
