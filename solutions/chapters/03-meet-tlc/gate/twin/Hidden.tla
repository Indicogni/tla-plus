\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for the gate 03 twin (parking meter). The engine copies this
   file to GateHidden.tla and checks it against the learner's spec. *)
EXTENDS ParkingMeter

\* @lesson 03-02
PaidInFull == cashbox >= tickets * Fee

\* @lesson 03-05
NothingLost == paper + tickets = Paper

\* @lesson 03-05
PaymentInRange == paid \in 0..Fee

\* @lesson 03-03
TicketSeen == tickets > 0

\* @lesson 03-03
RollEmptySeen == paper = 0

\* @lesson 03-03
CancellablePartial == paid > 0 /\ paid < Fee
=============================================================================
