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
TypeOK == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (checkpoint): the service is quiet, the engineer asleep, the network empty.
Init == FALSE                                \* GAP
\* <<< GAP g2

\* >>> GAP g3 (checkpoint): the alert fires: the service starts paging and sends a page.
Fire == FALSE                                \* GAP
\* <<< GAP g3

\* >>> GAP g4 (checkpoint): while it is paging, the service may send the page again. It cannot see the network.
Resend == FALSE                              \* GAP
\* <<< GAP g4

\* >>> GAP g5 (checkpoint): a page reaches the phone; the engineer wakes and answers with an ack.
Answer == FALSE                              \* GAP
\* <<< GAP g5

\* >>> GAP g6 (checkpoint): an ack reaches a service that is still paging; the alert is acknowledged.
Hear == FALSE                                \* GAP
\* <<< GAP g6

\* >>> GAP g7 (checkpoint): the network loses message m.
Lose(m) == FALSE                             \* GAP
\* <<< GAP g7

Next ==
    \/ Fire
    \/ Resend
    \/ Answer
    \/ Hear
    \/ \E m \in Msgs : Lose(m)

\* >>> GAP g8 (checkpoint): the behavior spec, with a minimal fairness that gets every alert acknowledged: no condition you cannot attribute to a real mechanism. Put no fairness on losing.
Spec == Init /\ [][Next]_vars               \* GAP
\* <<< GAP g8

\* The witness your cfg must reach: the alert was acknowledged.
Acknowledged == service = "acked"
=============================================================================
