\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 08 (notifications). The engine copies this file to
   GateHidden.tla and checks it against the learner's spec. *)
EXTENDS Notifier

\* @lesson 08-02
NoDoubleShow == \A n \in Notes : shown[n] <= 1

\* @lesson 08-05
KeepsResending == \A n \in Notes : n \notin unacked => shown[n] = 1

\* @lesson 08-05
AckedMeansShown == \A n \in acks : shown[n] = 1

\* @lesson 08-02
SeenMatchesShown == \A n \in Notes : (n \in seen) = (shown[n] = 1)

\* @lesson 08-05
EverythingDone == unacked = {} /\ \A n \in Notes : shown[n] = 1

\* @lesson 08-02
ShownNotYetAcked == \E n \in Notes : shown[n] = 1 /\ n \in unacked

\* @lesson 08-01
BothInFlightUnshown == net = Notes /\ seen = {}
=============================================================================
