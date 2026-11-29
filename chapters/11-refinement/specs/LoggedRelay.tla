\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE LoggedRelay ------------------------------
(* A channel through one relay, whose author used the name out for the
   relay's log of what it forwarded. What the receiver delivers is got, and
   the receiver has a bug: it puts each new message at the front. Lesson
   11-03 uses it to show that INSTANCE's default, "same name, same thing",
   can map the wrong variable and still pass. It abstracts away loss, acks
   and timing. *)
EXTENDS Naturals, Sequences

CONSTANTS
    Input,  \* the messages to send, in order; the cfgs set Input <- ThreeMessages
    None    \* a model value: "empty slot"

\* The cfgs set Input <- ThreeMessages: a cfg cannot write a sequence.
ThreeMessages == << "a", "b", "c" >>

VARIABLES
    sent,   \* how many messages of Input the sender has handed over
    outbox, \* the message waiting at the sender, or None
    out,    \* the relay's log: every message it has forwarded, in order
    inbox,  \* the message waiting at the receiver, or None
    got     \* what the receiver has delivered

vars == << sent, outbox, out, inbox, got >>

Msgs == {Input[i] : i \in 1..Len(Input)}

TypeOK ==
    /\ sent \in 0..Len(Input)
    /\ outbox \in Msgs \cup {None}
    /\ out \in Seq(Msgs)
    /\ inbox \in Msgs \cup {None}
    /\ got \in Seq(Msgs)

Init ==
    /\ sent = 0
    /\ outbox = None
    /\ out = << >>
    /\ inbox = None
    /\ got = << >>

Send ==
    /\ outbox = None
    /\ sent < Len(Input)
    /\ outbox' = Input[sent + 1]
    /\ sent' = sent + 1
    /\ UNCHANGED << out, inbox, got >>

\* The relay moves the message on and writes it in its log.
Forward ==
    /\ outbox # None
    /\ inbox = None
    /\ inbox' = outbox
    /\ out' = Append(out, outbox)
    /\ outbox' = None
    /\ UNCHANGED << sent, got >>

\* The bug: the receiver puts the new message in front of the old ones.
Receive ==
    /\ inbox # None
    /\ got' = << inbox >> \o got
    /\ inbox' = None
    /\ UNCHANGED << sent, outbox, out >>

\* Everything is delivered: the designed end, stated as an action.
Finished ==
    /\ sent = Len(Input)
    /\ outbox = None
    /\ inbox = None
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ Forward
    \/ Receive
    \/ Finished

Spec == Init /\ [][Next]_vars
=============================================================================
