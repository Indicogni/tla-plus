\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 10, twin (charging station). The engine copies
   this file to GateHidden.tla and checks it against the learner's spec. *)
EXTENDS ChargingStation

\* @lesson 10-04
ChargesInTurn == charging # 0 => charging = turn

\* @lesson 10-04
NotQueuedWhileCharging == charging # 0 => charging \notin queued

\* @lesson 10-05
ChargesOnlyPowered == charging # 0 => powered

\* @lesson 10-03
EveryCarCharges == \A c \in Bays : (c \in queued) ~> (charging = c)

\* @lesson 10-02
ChargerFreesUp == (charging # 0) ~> (charging = 0)

\* @lesson 10-01
FullLotSeen == charging # 0 /\ queued = Bays \ {charging}

\* @lesson 10-03
TurnOnEmptyBay == charging = 0 /\ queued # {} /\ turn \notin queued

\* @lesson 10-01
LastBayCharges == charging = N

\* @lesson 10-03
PowerCutAtACar == charging = 0 /\ ~powered /\ turn \in queued
=============================================================================
