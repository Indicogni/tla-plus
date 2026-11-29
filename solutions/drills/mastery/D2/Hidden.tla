\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for drill D2 (the allotment and its one hosepipe). The
   engine copies this file to GateHidden.tla and checks it against the
   learner's spec and mapping. Names start with Hidden so that they cannot
   clash with the learner's helpers. *)
EXTENDS HosepipeProps, FiniteSets

HiddenHasHose(p) == hose = p /\ ~carried

\* @lesson 03-05
HiddenTypes ==
    /\ gardener \in [Plots -> {"idle", "waiting", "watering"}]
    /\ hose \in Plots
    /\ carried \in BOOLEAN

\* @lesson 06-04
HiddenOnePlotWatering == Cardinality({p \in Plots : gardener[p] = "watering"}) <= 1

\* @lesson 06-03
HiddenWaterOnlyFromTheHose == \A p \in Plots : gardener[p] = "watering" => HiddenHasHose(p)

\* Nothing the requirement allows is forbidden: a spec that blocks a gardener
\* from wanting or giving up, or holds the hose up, passes every check above.
\* @lesson 02-04
HiddenGardenersAreFree ==
    \A p \in Plots :
        /\ gardener[p] = "idle" => ENABLED Want(p)
        /\ (gardener[p] = "waiting" /\ ~HiddenHasHose(p)) => ENABLED GiveUp(p)

\* @lesson 02-04
HiddenHoseIsNeverHeldUp ==
    \A p \in Plots :
        /\ (gardener[p] = "waiting" /\ HiddenHasHose(p)) => ENABLED Water(p)
        /\ gardener[p] = "watering" => ENABLED Done(p)
        /\ (gardener[p] = "idle" /\ HiddenHasHose(p)) => ENABLED WheelOn(p)
        /\ (hose = p /\ carried) => ENABLED Collect(p)

\* @lesson 04-03
HiddenHoseGoesToTheNextPlot == [][(~carried /\ carried') => hose' = (hose + 1) % N]_vars

\* @lesson 02-02
HiddenHoseMovesOnlyWhenWheeled == [][hose' # hose => (~carried /\ carried')]_vars

\* @lesson 02-01
HiddenWaitingGardenerWatersFirst == [][(~carried /\ carried') => gardener[hose] # "waiting"]_vars

\* @lesson 02-01
HiddenNoGivingUpWithTheHose ==
    [][\A p \in Plots : (gardener[p] = "waiting" /\ gardener'[p] = "idle") => ~HiddenHasHose(p)]_vars

\* @lesson 02-01
HiddenWateringNeedsAWait ==
    [][\A p \in Plots : (gardener[p] # "watering" /\ gardener'[p] = "watering") => gardener[p] = "waiting"]_vars

\* @lesson 02-02
HiddenDoneWheelsOn ==
    [][\A p \in Plots : (gardener[p] = "watering" /\ gardener'[p] # "watering") =>
            /\ gardener'[p] = "idle"
            /\ carried'
            /\ hose' = (p + 1) % N]_vars

\* @lesson 10-02
HiddenNobodyWaitsForever == \A p \in Plots : (gardener[p] = "waiting") ~> (gardener[p] # "waiting")

\* @lesson 10-05
HiddenHoseKeepsMoving == []<>carried

\* The mapping must see whose turn it is. Without this, a mapping that gives
\* nobody a turn passes Ref!Spec: every watering looks like a cancellation.
\* @lesson 11-03
HiddenMappingSeesTheTurn ==
    [][\A p \in Plots :
         /\ (gardener[p] = "waiting" /\ gardener'[p] = "watering") => Ref!Allot(p)
         /\ (gardener[p] = "watering" /\ gardener'[p] = "idle") => Ref!Release(p)]_vars

\* Witnesses.
\* @lesson 06-02
HiddenEveryoneElseWaiting ==
    \E p \in Plots :
        /\ gardener[p] = "watering"
        /\ \A o \in Plots \ {p} : gardener[o] = "waiting"

\* @lesson 10-03
HiddenHoseOnItsWayToAWaitingPlot == carried /\ gardener[hose] = "waiting"

\* @lesson 10-05
HiddenNothingToWaterWhileOthersWait ==
    /\ ~carried
    /\ gardener[hose] = "idle"
    /\ \E p \in Plots : gardener[p] = "waiting"
=============================================================================
