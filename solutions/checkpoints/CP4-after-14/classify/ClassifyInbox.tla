\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ClassifyInbox ----------------------------
(* Evidence for classify item 5, not a lesson model. Messages in flight are
   a set, and receiving a message does not take it out of the set. *)
EXTENDS Naturals

CONSTANT Msgs   \* the cfg uses {m1, m2}

VARIABLES
    net,        \* the messages sent so far, as a set
    received    \* how many times each message has been received

vars == << net, received >>

Init ==
    /\ net = {}
    /\ received = [m \in Msgs |-> 0]

Send(m) ==
    /\ m \notin net
    /\ net' = net \cup {m}
    /\ UNCHANGED received

\* Receiving reads a message and leaves it where it is. The bound on the
\* count only keeps the model finite.
Receive(m) ==
    /\ m \in net
    /\ received[m] < 2
    /\ received' = [received EXCEPT ![m] = received[m] + 1]
    /\ UNCHANGED net

Next ==
    \/ \E m \in Msgs : Send(m)
    \/ \E m \in Msgs : Receive(m)

Spec == Init /\ [][Next]_vars

\* Witness: one message received twice.
SameMessageTwice == \E m \in Msgs : received[m] = 2
=============================================================================
