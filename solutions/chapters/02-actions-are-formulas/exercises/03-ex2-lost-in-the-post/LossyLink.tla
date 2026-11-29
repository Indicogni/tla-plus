\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE LossyLink -------------------------------
(* A sender pushes a batch of three messages over a network link that may
   deliver each one or lose it. The spec does not say which: both are
   allowed. It abstracts away message contents, order and retries. *)
EXTENDS Naturals

VARIABLES
    sent,       \* messages sent so far in this batch, 0 to 3
    delivered,  \* messages that arrived
    lost        \* messages the network dropped

vars == << sent, delivered, lost >>

TypeOK ==
    /\ sent \in 0..3
    /\ delivered \in 0..3
    /\ lost \in 0..3

Init ==
    /\ sent = 0
    /\ delivered = 0
    /\ lost = 0

\* Send one message. The network then does one of two things with it, and
\* each disjunct must say what happens to delivered and to lost.
Send ==
    /\ sent < 3
    /\ sent' = sent + 1
    /\ \/ /\ delivered' = delivered + 1
          /\ UNCHANGED lost
\* >>> GAP g1 (core): or the network loses the message.
       \/ /\ lost' = lost + 1
          /\ UNCHANGED delivered
\* <<< GAP g1

\* When the batch is done, the counters start again for the next batch.
NewBatch ==
    /\ sent = 3
    /\ sent' = 0
    /\ delivered' = 0
    /\ lost' = 0

Next ==
    \/ Send
    \/ NewBatch

Spec == Init /\ [][Next]_vars

\* Every message sent was either delivered or lost, never both, never neither.
Accounted == sent = delivered + lost

\* Witnesses: a batch where everything arrives, and one where nothing does.
AllDelivered == delivered = 3
AllLost == lost = 3
=============================================================================
