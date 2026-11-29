\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE Retransmit ------------------------------
(* A sender retransmits one message over a channel that can lose it, until
   the receiver has it. The channel holds at most one copy: sending again
   while a copy is in flight changes nothing. It abstracts away
   acknowledgements, timers and message contents. *)
EXTENDS Naturals

VARIABLES
    inFlight,       \* a copy of the message is in the channel
    delivered       \* the receiver has the message

vars == << inFlight, delivered >>

TypeOK ==
    /\ inFlight \in BOOLEAN
    /\ delivered \in BOOLEAN

Init ==
    /\ inFlight = FALSE
    /\ delivered = FALSE

\* The sender puts a copy in the channel, until the message is delivered.
Send ==
    /\ ~delivered
    /\ ~inFlight
    /\ inFlight' = TRUE
    /\ UNCHANGED delivered

\* The channel loses the copy.
Lose ==
    /\ inFlight
    /\ inFlight' = FALSE
    /\ UNCHANGED delivered

\* The receiver takes the copy.
Deliver ==
    /\ inFlight
    /\ inFlight' = FALSE
    /\ delivered' = TRUE

\* The message has arrived: nothing is left to do.
Done ==
    /\ delivered
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ Lose
    \/ Deliver
    \/ Done

\* >>> GAP g1 (mixed): the fairness that makes EventuallyDelivered hold, and no more than the system really has.
Fairness ==
    /\ WF_vars(Send)                         \* GAP
    /\ WF_vars(Deliver)                      \* GAP
\* <<< GAP g1

Spec == Init /\ [][Next]_vars /\ Fairness

\* The receiver eventually has the message.
EventuallyDelivered == <>delivered

\* Witness: the message has arrived.
Arrived == delivered
=============================================================================
