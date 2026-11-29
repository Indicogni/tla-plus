\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------------- MODULE Pager ---------------------------------
(* One alert, the paging service that raises it, the on-call engineer's
   phone, and the network between them, which loses messages and delivers
   the survivors in any order. It abstracts away the alert's contents,
   escalation to a second engineer, clocks and timeouts: a retry may come at
   any moment, and the engineer answers whatever page reaches the phone. *)

\* The two kinds of message on the network.
Msgs == {"page", "ack"}

VARIABLES
    service,    \* the paging service: "quiet", "paging" or "acked"
    engineer,   \* the on-call engineer: "asleep" or "aware"
    net         \* the set of messages in flight: a page, an ack, both, or none

vars == << service, engineer, net >>

\* >>> GAP g1 (checkpoint): the type of each variable.
TypeOK ==
    /\ service \in {"quiet", "paging", "acked"}
    /\ engineer \in {"asleep", "aware"}
    /\ net \subseteq Msgs
\* <<< GAP g1

\* >>> GAP g2 (checkpoint): the service is quiet, the engineer asleep, the network empty.
Init ==
    /\ service = "quiet"
    /\ engineer = "asleep"
    /\ net = {}
\* <<< GAP g2

\* >>> GAP g3 (checkpoint): the alert fires: the service starts paging and sends a page.
Fire ==
    /\ service = "quiet"
    /\ service' = "paging"
    /\ net' = net \cup {"page"}
    /\ UNCHANGED engineer
\* <<< GAP g3

\* >>> GAP g4 (checkpoint): while it is paging, the service may send the page again. It cannot see the network.
Resend ==
    /\ service = "paging"
    /\ net' = net \cup {"page"}
    /\ UNCHANGED << service, engineer >>
\* <<< GAP g4

\* >>> GAP g5 (checkpoint): a page reaches the phone; the engineer wakes and answers with an ack.
Answer ==
    /\ "page" \in net
    /\ engineer' = "aware"
    /\ net' = (net \ {"page"}) \cup {"ack"}
    /\ UNCHANGED service
\* <<< GAP g5

\* >>> GAP g6 (checkpoint): an ack reaches a service that is still paging; the alert is acknowledged.
Hear ==
    /\ "ack" \in net
    /\ service = "paging"
    /\ service' = "acked"
    /\ net' = net \ {"ack"}
    /\ UNCHANGED engineer
\* <<< GAP g6

\* >>> GAP g7 (checkpoint): the network loses message m.
Lose(m) ==
    /\ m \in net
    /\ net' = net \ {m}
    /\ UNCHANGED << service, engineer >>
\* <<< GAP g7

Next ==
    \/ Fire
    \/ Resend
    \/ Answer
    \/ Hear
    \/ \E m \in Msgs : Lose(m)

\* >>> GAP g8 (checkpoint): the behavior spec, with a minimal fairness that gets every alert acknowledged: no condition you cannot attribute to a real mechanism. Put no fairness on losing.
\* Each fairness condition, and the mechanism it stands for:
\* - Resend, weak: while the alert is open and no page is in flight, a
\*   Resend step stays possible until one happens or an ack closes the
\*   alert. That is the service's retry timer. With a page in flight,
\*   Resend changes nothing, so weak fairness does not ask for it.
\* - Answer and Hear, strong: Lose can take the message away again and
\*   again, so each is enabled only now and then, and weak fairness would
\*   let the network win every race. Strong fairness on a receive is the
\*   fair-loss assumption, written on the receive step: a message sent
\*   again and again is not lost every time. On Answer it also assumes
\*   that a paged engineer, once woken, does answer.
\* - Fire: none. Nothing promises an incident. Lose: none. Losing is
\*   allowed, never owed.
\* These are assumptions about the network, the phone and a person, not
\* facts about the design. A permanent partition, a phone that is switched
\* off, or an engineer who never answers breaks them, and real paging adds
\* escalation for exactly that reason. What a pass says: TLC found no
\* violation of Liveness in this one-alert model, under these fairness
\* assumptions.
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ WF_vars(Resend)
    /\ SF_vars(Answer)
    /\ SF_vars(Hear)
\* <<< GAP g8

\* The witness your cfg must reach: the alert was acknowledged.
Acknowledged == service = "acked"
=============================================================================
