\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 08 twin (sensor readings). The engine copies this
   file to GateHidden.tla and checks it against the learner's spec. *)
EXTENDS Collector, Integers, TLC

\* The reference's type invariant, checked whatever the learner's TypeOK says.
\* @lesson 08-01
ReferenceTypeOK ==
    /\ outbox \subseteq Readings
    /\ uplink \subseteq Readings
    /\ confirms \subseteq Readings
    /\ stored \subseteq Readings
    /\ counted \in [Readings -> Nat]

\* Every initial state is the one the requirement describes: every reading in
\* the outbox, nothing in flight, nothing counted. An invariant guarded by the
\* level, because a state predicate written as a PROPERTY makes TLC warn.
\* @lesson 08-01
StartsEmpty ==
    TLCGet("level") = 1 =>
        /\ outbox = Readings
        /\ uplink = {}
        /\ confirms = {}
        /\ stored = {}
        /\ counted = [r \in Readings |-> 0]

\* The collector counts only what the sensor transmitted.
\* @lesson 08-01
CountedWasTransmitted == \A r \in Readings : counted[r] > 0 => r \in uplink

\* @lesson 08-02
NoDoubleCount == \A r \in Readings : counted[r] <= 1

\* @lesson 08-05
KeepsRetransmitting == \A r \in Readings : r \notin outbox => counted[r] = 1

\* @lesson 08-05
ConfirmedMeansCounted == \A r \in confirms : counted[r] = 1

\* @lesson 08-02
StoredMatchesCounted == \A r \in Readings : (r \in stored) = (counted[r] = 1)

\* @lesson 08-04
CountedMeansConfirmed == \A r \in stored : r \in confirms

\* @lesson 08-05
EverythingDone == outbox = {} /\ \A r \in Readings : counted[r] = 1

\* @lesson 08-02
CountedNotYetConfirmed == \E r \in Readings : counted[r] = 1 /\ r \in outbox

\* @lesson 08-01
BothInFlightUncounted == uplink = Readings /\ stored = {}
\* The learner's TypeOK, tried on a state where one variable holds a value of
\* the wrong kind: it must reject each one. A number in a set of model values
\* and a negative count (hence Integers) compare cleanly with Readings and Nat.
BadOutbox == INSTANCE Collector WITH outbox <- {0}
BadUplink == INSTANCE Collector WITH uplink <- {0}
BadConfirms == INSTANCE Collector WITH confirms <- {0}
BadStored == INSTANCE Collector WITH stored <- {0}
BadCounted == INSTANCE Collector WITH counted <- [r \in Readings |-> -1]

\* @lesson 08-01
TypeOKCoversEveryVariable ==
    /\ ~BadOutbox!TypeOK
    /\ ~BadUplink!TypeOK
    /\ ~BadConfirms!TypeOK
    /\ ~BadStored!TypeOK
    /\ ~BadCounted!TypeOK
=============================================================================
