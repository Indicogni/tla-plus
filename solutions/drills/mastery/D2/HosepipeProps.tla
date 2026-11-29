\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE HosepipeProps -----------------------------
(* Your properties and your refinement mapping for drill D2. The grader
   checks Safety and Liveness on the reference spec and on every mutant, and
   Ref!Spec and Ref!Liveness on your spec. HosepipeProps.live.cfg checks all
   of them on your spec, for your own runs. *)
EXTENDS Hosepipe

\* >>> GAP g1 (drill): one plot watering at a time, and only from the hose.
Safety == \A p \in Plots : gardener[p] = "watering" => (hose = p /\ ~carried)
\* <<< GAP g1

\* >>> GAP g2 (drill): no gardener waits for ever: a waiting gardener gives up or gets the hose.
Liveness == \A p \in Plots : (gardener[p] = "waiting") ~> (gardener[p] # "waiting")
\* <<< GAP g2

\* >>> GAP g3 (drill): the mapping. Who is on the society's rota, read off the allotment's variables?
Ref == INSTANCE GateRef WITH wants <- {p \in Plots : gardener[p] = "waiting"},
                             turn <- {p \in Plots : gardener[p] = "watering"}
\* <<< GAP g3

\* For your own runs of HosepipeProps.live.cfg: the cfg names these three.
FollowsRota == Ref!Spec
RotaLiveness == Ref!Liveness
RotaTurnTaken == Ref!TurnTaken
=============================================================================
