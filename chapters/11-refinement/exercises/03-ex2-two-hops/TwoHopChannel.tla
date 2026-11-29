\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE TwoHopChannel -----------------------------
(* A channel built from two one-slot hops: the sender's outbox, then a relay,
   then the receiver. A message moves outbox -> relay -> receiver, one hop per
   step, and each slot holds at most one message. It abstracts away loss,
   acks and timing. *)
EXTENDS Naturals, Sequences

CONSTANTS
    Input,  \* the messages to send, in order; the cfg sets Input <- ThreeMessages,
            \* so two messages can be in flight at once, one per hop
    None    \* a model value: "empty slot"

\* The cfg sets Input <- ThreeMessages: a cfg cannot write a sequence.
ThreeMessages == << "a", "b", "c" >>

VARIABLES
    sent,   \* how many messages of Input the sender has put in its outbox
    outbox, \* the message waiting at the sender, or None
    relay,  \* the message waiting at the relay, or None
    out     \* messages delivered, in order

vars == << sent, outbox, relay, out >>

Msgs == {Input[i] : i \in 1..Len(Input)}

TypeOK ==
    /\ sent \in 0..Len(Input)
    /\ outbox \in Msgs \cup {None}
    /\ relay \in Msgs \cup {None}
    /\ out \in Seq(Msgs)

Init ==
    /\ sent = 0
    /\ outbox = None
    /\ relay = None
    /\ out = << >>

Send ==
    /\ outbox = None
    /\ sent < Len(Input)
    /\ outbox' = Input[sent + 1]
    /\ sent' = sent + 1
    /\ UNCHANGED << relay, out >>

Forward ==
    /\ outbox # None
    /\ relay = None
    /\ relay' = outbox
    /\ outbox' = None
    /\ UNCHANGED << sent, out >>

Deliver ==
    /\ relay # None
    /\ out' = Append(out, relay)
    /\ relay' = None
    /\ UNCHANGED << sent, outbox >>

\* Everything is delivered: the designed end, stated as an action.
Finished ==
    /\ sent = Len(Input)
    /\ outbox = None
    /\ relay = None
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ Forward
    \/ Deliver
    \/ Finished

Spec == Init /\ [][Next]_vars
=============================================================================
