\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ReliableChannel ----------------------------
(* The intent of a channel that never loses, duplicates or reorders: the
   sender hands over its messages in order, and the receiver gets each one
   exactly once, in the same order. It abstracts away bits, acks, timeouts
   and the network. Chapter 08's alternating bit protocol is checked against
   it. *)
EXTENDS Naturals, Sequences

CONSTANT Input  \* the messages the sender hands over, in order; the cfgs use
                \* three, so the protocol's one-bit sequence number wraps

VARIABLES
    sent,   \* how many messages of Input the sender has handed over
    q,      \* messages handed over and not yet delivered, oldest first
    out     \* messages delivered so far, in order

\* The cfgs set Input <- ThreeMessages: a cfg cannot write a sequence.
ThreeMessages == << "a", "b", "c" >>

vars == << sent, q, out >>

TypeOK ==
    /\ sent \in 0..Len(Input)
    /\ q \in Seq({Input[i] : i \in 1..Len(Input)})
    /\ out \in Seq({Input[i] : i \in 1..Len(Input)})

Init ==
    /\ sent = 0
    /\ q = << >>
    /\ out = << >>

Send ==
    /\ sent < Len(Input)
    /\ q' = Append(q, Input[sent + 1])
    /\ sent' = sent + 1
    /\ UNCHANGED out

Deliver ==
    /\ q # << >>
    /\ out' = Append(out, Head(q))
    /\ q' = Tail(q)
    /\ UNCHANGED sent

\* Everything is delivered and nothing is left to do. Stated as an action so
\* that the end is a designed state, not a deadlock.
Finished ==
    /\ sent = Len(Input)
    /\ q = << >>
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ Deliver
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Weak fairness on Deliver. It is a fairness condition, not a promise by
\* itself: together with the safety part, Spec, it means that every message
\* handed over is eventually delivered.
Liveness == WF_vars(Deliver)

FairSpec == Spec /\ Liveness

\* Nothing lost, duplicated or reordered: delivered then pending is exactly
\* what was handed over.
InOrder == out \o q = SubSeq(Input, 1, sent)

\* Witness: every message was delivered.
AllDelivered == out = Input
=============================================================================
