\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE GateHidden -----------------------------
(* Hidden checks for gate 09 twin (deli counter). The engine copies this file to
   GateHidden.tla and checks it against the learner's spec. *)
EXTENDS DeliCounter, TLC

\* @lesson 09-01
OpenOnlyAtClerk == \A s \in Places : window[s] = "open" => s = clerk

\* The start the requirement describes. TLCGet("level") is 1 in an initial state.
\* @lesson 09-01
StartsAsDescribed ==
    TLCGet("level") = 1 =>
        /\ clerk = 1
        /\ heading = "right"
        /\ tickets = {}
        /\ \A s \in Places : window[s] = "shut"

\* The clerk turns round only when some station is waiting.
\* @lesson 09-01
TurnsOnlyForTickets == [][heading' # heading => tickets # {}]_vars

\* @lesson 09-05
OpenMeansServed == \A s \in Places : window[s] = "open" => s \notin tickets

\* @lesson 09-04
TicketsServed == \A s \in Places : (s \in tickets) ~> (window[s] = "open")

\* @lesson 09-03
LastStationServed == window[Stations] = "open"

\* @lesson 09-02
TurnedAndBack == heading = "left" /\ window[1] = "open"

\* @lesson 09-03
EveryoneWaiting == tickets = Places
=============================================================================
