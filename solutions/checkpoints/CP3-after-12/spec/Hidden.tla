\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for checkpoint CP3 (the pager). The engine copies this file
   to GateHidden.tla and checks it against the learner's spec. It extends
   PagerProps, not Pager, so that two checks can read the learner's mapping:
   without them an all-stutter mapping passes step 7 vacuously, and a broken
   mapping fails step 7 with no lesson named. *)
EXTENDS PagerProps

\* @lesson 05-05
HiddenTypes ==
    /\ service \in {"quiet", "paging", "acked"}
    /\ engineer \in {"asleep", "aware"}
    /\ net \subseteq Msgs

\* Nobody is paged before the alert fires.
\* @lesson 08-01
NoWakeWithoutAlert == engineer = "aware" => service # "quiet"

\* The network carries an ack only if the engineer sent one.
\* @lesson 08-02
NoAckWithoutAnswer == "ack" \in net => engineer = "aware"

\* @lesson 08-05
NoCloseWithoutAnswer == service = "acked" => engineer = "aware"

\* An acknowledged alert stays acknowledged.
\* @lesson 04-03
AckIsFinal == [][service = "acked" => service' = "acked"]_service

\* The step that starts paging puts a page on the network.
\* @lesson 08-01
FireSendsPage ==
    [][(service = "quiet" /\ service' = "paging") => "page" \in net']_vars

\* Through the mapping, the handbook sees the incident happen: the alert
\* firing is its Raise, the engineer waking its Notice, the ack arriving its
\* Confirm. An all-stutter mapping fails here.
\* @lesson 11-03
MappingSeesTheIncident ==
    [][ /\ (service = "quiet" /\ service' = "paging") => Ref!Raise
        /\ (engineer = "asleep" /\ engineer' = "aware") => Ref!Notice
        /\ (service = "paging" /\ service' = "acked") => Ref!Confirm ]_vars

\* Through the mapping, every pager step is a handbook step or a stutter: the
\* box half of Ref!Spec, under a name TLC can report.
\* @lesson 11-04
MappingStepsAreHandbookSteps == [][Ref!StepOrStutter]_vars

\* Every alert that fires wakes the engineer and is acknowledged. One
\* PROPERTY, not two, so that TLC names it when it fails.
\* @lesson 10-03
EveryAlertAcked ==
    /\ (service = "paging") ~> (engineer = "aware")
    /\ (service = "paging") ~> (service = "acked")

\* The page was lost before it reached the phone.
\* @lesson 08-02
PageLostSeen == service = "paging" /\ engineer = "asleep" /\ net = {}

\* The engineer answered and the ack was lost: the service must try again.
\* @lesson 08-02
AckLostSeen == service = "paging" /\ engineer = "aware" /\ net = {}

\* The service sent the page again after the engineer had answered, and that
\* copy is still in flight after the ack.
\* @lesson 08-03
StrayPageAfterAck == service = "acked" /\ "page" \in net

\* A stray page reached the phone after the alert closed, and the phone
\* answered it: the phone cannot see the service.
\* @lesson 08-05
StrayAckAfterAck == service = "acked" /\ "ack" \in net

\* @lesson 10-05
BothInFlight == "page" \in net /\ "ack" \in net
=============================================================================
