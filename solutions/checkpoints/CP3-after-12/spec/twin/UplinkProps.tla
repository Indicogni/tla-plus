\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE UplinkProps ------------------------------
(* Your properties and your refinement mapping for the uplink. The grader
   checks Safety and Liveness on the reference spec and on every mutant,
   and Ref!Spec and Ref!Liveness on your spec, and its hidden checks read
   your mapping too. UplinkProps.live.cfg checks all of them on your spec,
   for your own runs. *)
EXTENDS Uplink

\* >>> GAP g1 (checkpoint): the craft never acts on a command nobody issued, and the station never reports a command done that the craft did not carry out. State it over the variables.
\* The first and third conjuncts are the operator's two sentences. The
\* second, about the reply in flight, is a strengthening they do not ask
\* for; a Safety without it also passes the grader.
Safety ==
    /\ craft = "done" => station # "idle"
    /\ "reply" \in link => craft = "done"
    /\ station = "confirmed" => craft = "done"
\* <<< GAP g1

\* >>> GAP g2 (checkpoint): every command that is issued is confirmed sooner or later.
Liveness == (station = "sending") ~> (station = "confirmed")
\* <<< GAP g2

\* >>> GAP g3 (checkpoint): the mapping. Which state of the operations manual is the command in, read off the uplink's variables?
Ref == INSTANCE GateRef WITH
    command <- CASE station = "idle"      -> "none"
                 [] station = "confirmed" -> "confirmed"
                 [] craft = "done"        -> "executed"
                 [] OTHER                 -> "issued"
\* <<< GAP g3

\* For your own runs of UplinkProps.live.cfg, which names these three.
\* Ref!Spec comes in two halves, as in the name-cart trace, so that TLC
\* names the half that fails. ManualInit or ManualSteps failing: reread
\* 11-03 (mappings) and 11-04 (refinement traces, stuttering).
\* ManualLiveness failing: reread 11-05 (fairness under refinement).
ManualInit == Ref!Init
ManualSteps == [][Ref!StepOrStutter]_vars
ManualLiveness == Ref!Liveness
=============================================================================
