\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 08 (notifications). The engine copies this file to
   GateHidden.tla and checks it against the learner's spec. *)
EXTENDS Notifier, Integers, TLC

\* The reference's type invariant, checked whatever the learner's TypeOK says.
\* @lesson 08-01
ReferenceTypeOK ==
    /\ unacked \subseteq Notes
    /\ net \subseteq Notes
    /\ acks \subseteq Notes
    /\ seen \subseteq Notes
    /\ shown \in [Notes -> Nat]

\* Every initial state is the one the requirement describes: everything
\* waiting, nothing in flight, nothing displayed. An invariant guarded by the
\* level, because a state predicate written as a PROPERTY makes TLC warn.
\* @lesson 08-01
StartsEmpty ==
    TLCGet("level") = 1 =>
        /\ unacked = Notes
        /\ net = {}
        /\ acks = {}
        /\ seen = {}
        /\ shown = [n \in Notes |-> 0]

\* The phone displays only what the server sent.
\* @lesson 08-01
DisplayedWasSent == \A n \in Notes : shown[n] > 0 => n \in net

\* @lesson 08-02
NoDoubleShow == \A n \in Notes : shown[n] <= 1

\* @lesson 08-05
KeepsResending == \A n \in Notes : n \notin unacked => shown[n] = 1

\* @lesson 08-05
AckedMeansShown == \A n \in acks : shown[n] = 1

\* @lesson 08-02
SeenMatchesShown == \A n \in Notes : (n \in seen) = (shown[n] = 1)

\* @lesson 08-04
DisplayedMeansAcked == \A n \in seen : n \in acks

\* @lesson 08-05
EverythingDone == unacked = {} /\ \A n \in Notes : shown[n] = 1

\* @lesson 08-02
ShownNotYetAcked == \E n \in Notes : shown[n] = 1 /\ n \in unacked

\* @lesson 08-01
BothInFlightUnshown == net = Notes /\ seen = {}
\* The learner's TypeOK, tried on a state where one variable holds a value of
\* the wrong kind: it must reject each one. A number in a set of model values
\* and a negative count (hence Integers) compare cleanly with Notes and Nat.
BadUnacked == INSTANCE Notifier WITH unacked <- {0}
BadNet == INSTANCE Notifier WITH net <- {0}
BadAcks == INSTANCE Notifier WITH acks <- {0}
BadSeen == INSTANCE Notifier WITH seen <- {0}
BadShown == INSTANCE Notifier WITH shown <- [n \in Notes |-> -1]

\* @lesson 08-01
TypeOKCoversEveryVariable ==
    /\ ~BadUnacked!TypeOK
    /\ ~BadNet!TypeOK
    /\ ~BadAcks!TypeOK
    /\ ~BadSeen!TypeOK
    /\ ~BadShown!TypeOK
=============================================================================
