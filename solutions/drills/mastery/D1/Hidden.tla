\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for drill D1 (the canal lock). The engine copies this file to
   GateHidden.tla and checks it against the learner's spec. Names start with
   Hidden so that they cannot clash with the learner's helpers. *)
EXTENDS CanalLock

HiddenInChamber == {b \in Boats : pos[b] = "chamber"}
HiddenWaiting == {b \in Boats : pos[b] = "below"}
HiddenRoom == Cardinality(HiddenInChamber) < Capacity

\* @lesson 03-05
HiddenTypes ==
    /\ level \in {"low", "high"}
    /\ lowerOpen \in BOOLEAN
    /\ upperOpen \in BOOLEAN
    /\ pos \in [Boats -> {"below", "chamber", "above"}]

\* @lesson 06-04
HiddenGatesNeverBothOpen == ~(lowerOpen /\ upperOpen)

\* @lesson 02-04
HiddenLowerGateOnLowWater == lowerOpen => level = "low"

\* @lesson 02-04
HiddenUpperGateOnHighWater == upperOpen => level = "high"

\* @lesson 05-01
HiddenChamberNotOverfull == Cardinality(HiddenInChamber) <= Capacity

\* @lesson 04-03
HiddenWaterMovesBehindShutGates ==
    [][level' # level => /\ ~lowerOpen /\ ~upperOpen
                         /\ ~lowerOpen' /\ ~upperOpen']_vars

\* @lesson 02-01
HiddenBoatsUseOpenGates ==
    [][\A b \in Boats :
         /\ (pos[b] = "below" /\ pos'[b] = "chamber") => lowerOpen
         /\ (pos[b] = "chamber" /\ pos'[b] = "above") => upperOpen]_vars

\* @lesson 04-02
HiddenBoatsOnlyGoUp ==
    [][\A b \in Boats :
         /\ pos[b] = "below" => pos'[b] \in {"below", "chamber"}
         /\ pos[b] = "chamber" => pos'[b] \in {"chamber", "above"}
         /\ pos[b] = "above" => pos'[b] = "above"]_vars

\* The keeper's standing orders, one action property each. Without these, a
\* keeper who opens or shuts a gate early still passes when fairness is
\* strong enough to repair the damage.
\* @lesson 02-01
HiddenOrderOpenLower ==
    [][(~lowerOpen /\ lowerOpen') => (HiddenWaiting # {} /\ HiddenRoom)]_vars

\* @lesson 02-01
HiddenOrderCloseLower ==
    [][(lowerOpen /\ ~lowerOpen') => (HiddenWaiting = {} \/ ~HiddenRoom)]_vars

\* @lesson 02-01
HiddenOrderFill ==
    [][(level = "low" /\ level' = "high") => HiddenInChamber # {}]_vars

\* @lesson 02-01
HiddenOrderOpenUpper ==
    [][(~upperOpen /\ upperOpen') => HiddenInChamber # {}]_vars

\* @lesson 02-01
HiddenOrderCloseUpper ==
    [][(upperOpen /\ ~upperOpen') => HiddenInChamber = {}]_vars

\* @lesson 02-01
HiddenOrderDrain ==
    [][(level = "high" /\ level' = "low") => HiddenInChamber = {}]_vars

\* @lesson 10-02
HiddenEveryBoatUp == <>(\A b \in Boats : pos[b] = "above")

\* Witnesses.
\* @lesson 06-02
HiddenFullChamberRising ==
    /\ Cardinality(HiddenInChamber) = Capacity
    /\ level = "high"
    /\ \E b \in Boats : pos[b] = "below"

\* @lesson 10-05
HiddenLastBoatAlone ==
    /\ Cardinality(HiddenInChamber) = 1
    /\ \A b \in Boats : pos[b] # "below"
    /\ upperOpen

\* @lesson 09-05
HiddenAllUpAndDrained ==
    /\ \A b \in Boats : pos[b] = "above"
    /\ level = "low"
    /\ ~lowerOpen
    /\ ~upperOpen
=============================================================================
