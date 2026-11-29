\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE GateHidden -----------------------------
(* Hidden checks for gate 09 (dumbwaiter). The engine copies this file to
   GateHidden.tla and checks it against the learner's spec. *)
EXTENDS Dumbwaiter, TLC

\* @lesson 09-01
OpenOnlyAtCar == \A f \in Floors : hatch[f] = "open" => f = car

\* The start the requirement describes. TLCGet("level") is 1 in an initial state.
\* @lesson 09-01
StartsAsDescribed ==
    TLCGet("level") = 1 =>
        /\ car = 1
        /\ dir = "up"
        /\ calls = {}
        /\ \A f \in Floors : hatch[f] = "closed"

\* The car turns round only when some floor is waiting.
\* @lesson 09-01
TurnsOnlyForCalls == [][dir' # dir => calls # {}]_vars

\* @lesson 09-05
OpenMeansAnswered == \A f \in Floors : hatch[f] = "open" => f \notin calls

\* @lesson 09-04
CallsAnswered == \A f \in Floors : (f \in calls) ~> (hatch[f] = "open")

\* @lesson 09-03
TopServed == hatch[Top] = "open"

\* @lesson 09-02
TurnedAndBack == dir = "down" /\ hatch[1] = "open"

\* @lesson 09-03
EveryoneWaiting == calls = Floors
=============================================================================
