\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE FairLink -------------------------------
(* One message over a set network, and the question chapters 09 and 10 make
   precise: must it ever arrive? Spec allows a behavior in which the message
   sits in the set forever; FairSpec adds weak fairness on Send and on Deliver,
   which rules that behavior out. It abstracts away everything but one send and one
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

\* The message has arrived and nothing else will happen; the last state repeats.
Finished ==
    /\ got
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ Deliver
    \/ Finished

Spec == Init /\ [][Next]_vars

\* WF_vars(A), read "weakly fair A": if A stays enabled, A eventually happens.
\* Chapter 10 defines it. With one message, WF on Deliver is fairness on
\* delivering that message: it cannot sit in the set forever. With several
\* messages, fairness has to be per message, one WF_vars(Deliver(m)) for each
\* m; fairness on "some delivery" lets one message wait forever whenever some
\* other delivery stays possible.
FairSpec == Spec /\ WF_vars(Send) /\ WF_vars(Deliver)

\* <> is read "eventually". Chapter 09 defines it.
Arrives == <>got

\* Witness: the message really does arrive in some behavior.
Got == got
=============================================================================
