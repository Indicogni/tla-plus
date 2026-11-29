\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE LossyFairLink ----------------------------
(* FairLink with one change, marked below: an explicit Lose action. Under weak
   fairness on delivering it, the one message in the set must arrive, so loss
   is no longer free: to model it, the spec has to say it. Lose empties the
   set, Deliver is then disabled for good, and fairness has nothing to insist
   on. It abstracts away everything but one send, one loss and one
   delivery. *)
EXTENDS Naturals

VARIABLES
    sent,   \* TRUE once the sender has sent its one message
    msgs,   \* messages in flight: the network, a set
    got     \* TRUE once the receiver has the message

vars == << sent, msgs, got >>

TypeOK ==
    /\ sent \in BOOLEAN
    /\ msgs \subseteq {"hello"}
    /\ got \in BOOLEAN

Init ==
    /\ sent = FALSE
    /\ msgs = {}
    /\ got = FALSE

\* The sender sends once and never again: there are no retries here.
Send ==
    /\ ~sent
    /\ sent' = TRUE
    /\ msgs' = {"hello"}
    /\ UNCHANGED got

Deliver ==
    /\ "hello" \in msgs
    /\ msgs' = msgs \ {"hello"}
    /\ got' = TRUE
    /\ UNCHANGED sent

\* CHANGED from FairLink: the network loses the message.
Lose ==
    /\ "hello" \in msgs
    /\ msgs' = msgs \ {"hello"}
    /\ UNCHANGED << sent, got >>

\* The message has arrived, or is gone for good, and nothing else will happen;
\* the last state repeats.
Finished ==
    /\ \/ got
       \/ sent /\ msgs = {}
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ Deliver
    \/ Lose
    \/ Finished

Spec == Init /\ [][Next]_vars

\* WF_vars(A), read "weakly fair A": if A stays enabled, A eventually happens.
\* Chapter 10 defines it. With one message, WF on Deliver is fairness on
\* delivering that message: it cannot sit in the set forever. With several
\* messages, fairness has to be per message, one WF_vars(Deliver(m)) for each
\* m; fairness on "some delivery" lets one message wait forever.
FairSpec == Spec /\ WF_vars(Send) /\ WF_vars(Deliver)

\* <> is read "eventually". Chapter 09 defines it.
Arrives == <>got

\* Witness: the message really does arrive in some behavior.
Got == got
=============================================================================
