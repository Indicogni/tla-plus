\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for drill D1-twin (the airlock). The engine copies this file
   to GateHidden.tla and checks it against the learner's spec. Names start
   with Hidden so that they cannot clash with the learner's helpers. *)
EXTENDS Airlock

HiddenInAirlock == {c \in Crew : where[c] = "airlock"}
HiddenWaiting == {c \in Crew : where[c] = "station"}
HiddenRoom == Cardinality(HiddenInAirlock) < Capacity

\* @lesson 03-05
HiddenTypes ==
    /\ pressure \in {"air", "vacuum"}
    /\ innerOpen \in BOOLEAN
    /\ outerOpen \in BOOLEAN
    /\ where \in [Crew -> {"station", "airlock", "outside"}]

\* @lesson 06-04
HiddenHatchesNeverBothOpen == ~(innerOpen /\ outerOpen)

\* @lesson 02-04
HiddenInnerHatchInAir == innerOpen => pressure = "air"

\* @lesson 02-04
HiddenOuterHatchInVacuum == outerOpen => pressure = "vacuum"

\* @lesson 05-01
HiddenAirlockNotOverfull == Cardinality(HiddenInAirlock) <= Capacity

\* @lesson 04-03
HiddenPressureChangesBehindShutHatches ==
    [][pressure' # pressure => /\ ~innerOpen /\ ~outerOpen
                         /\ ~innerOpen' /\ ~outerOpen']_vars

\* @lesson 02-01
HiddenCrewUseOpenHatches ==
    [][\A c \in Crew :
         /\ (where[c] = "station" /\ where'[c] = "airlock") => innerOpen
         /\ (where[c] = "airlock" /\ where'[c] = "outside") => outerOpen]_vars

\* @lesson 04-02
HiddenCrewOnlyGoOut ==
    [][\A c \in Crew :
         /\ where[c] = "station" => where'[c] \in {"station", "airlock"}
         /\ where[c] = "airlock" => where'[c] \in {"airlock", "outside"}
         /\ where[c] = "outside" => where'[c] = "outside"]_vars

\* The operator's standing orders, one action property each. Without these, a
\* operator who opens or shuts a hatch early still passes when fairness is
\* strong enough to repair the damage.
\* @lesson 02-01
HiddenOrderOpenInner ==
    [][(~innerOpen /\ innerOpen') => (HiddenWaiting # {} /\ HiddenRoom)]_vars

\* @lesson 02-01
HiddenOrderCloseInner ==
    [][(innerOpen /\ ~innerOpen') => (HiddenWaiting = {} \/ ~HiddenRoom)]_vars

\* @lesson 02-01
HiddenOrderPumpDown ==
    [][(pressure = "air" /\ pressure' = "vacuum") => HiddenInAirlock # {}]_vars

\* @lesson 02-01
HiddenOrderOpenOuter ==
    [][(~outerOpen /\ outerOpen') => HiddenInAirlock # {}]_vars

\* @lesson 02-01
HiddenOrderCloseOuter ==
    [][(outerOpen /\ ~outerOpen') => HiddenInAirlock = {}]_vars

\* @lesson 02-01
HiddenOrderRepressurize ==
    [][(pressure = "vacuum" /\ pressure' = "air") => HiddenInAirlock = {}]_vars

\* @lesson 10-02
HiddenEveryoneOutside == <>(\A c \in Crew : where[c] = "outside")

\* Witnesses.
\* @lesson 06-02
HiddenFullAirlockPumping ==
    /\ Cardinality(HiddenInAirlock) = Capacity
    /\ pressure = "vacuum"
    /\ \E c \in Crew : where[c] = "station"

\* @lesson 10-05
HiddenLastOneAlone ==
    /\ Cardinality(HiddenInAirlock) = 1
    /\ \A c \in Crew : where[c] # "station"
    /\ outerOpen

\* @lesson 09-05
HiddenAllOutAndRepressurized ==
    /\ \A c \in Crew : where[c] = "outside"
    /\ pressure = "air"
    /\ ~innerOpen
    /\ ~outerOpen
=============================================================================
