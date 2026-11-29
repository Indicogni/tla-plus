\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 08 twin (sensor readings). The engine copies this
   file to GateHidden.tla and checks it against the learner's spec. *)
EXTENDS Collector

\* @lesson 08-02
NoDoubleCount == \A r \in Readings : counted[r] <= 1

\* @lesson 08-05
KeepsRetransmitting == \A r \in Readings : r \notin outbox => counted[r] = 1

\* @lesson 08-05
ConfirmedMeansCounted == \A r \in confirms : counted[r] = 1

\* @lesson 08-02
StoredMatchesCounted == \A r \in Readings : (r \in stored) = (counted[r] = 1)

\* @lesson 08-05
EverythingDone == outbox = {} /\ \A r \in Readings : counted[r] = 1

\* @lesson 08-02
CountedNotYetConfirmed == \E r \in Readings : counted[r] = 1 /\ r \in outbox

\* @lesson 08-01
BothInFlightUncounted == uplink = Readings /\ stored = {}
=============================================================================
