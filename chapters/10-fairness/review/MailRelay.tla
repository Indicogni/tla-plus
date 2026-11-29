\* UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE MailRelay -------------------------------
(* The outbound mail relay. Each region has its own outbound queue; one relay
   worker forwards a batch from any queue that has mail. A queue holds at most
   one batch at a time in this model: a new batch for a region waits until the
   previous one has gone. Abstracts away message contents, sizes and
   connection setup. *)
EXTENDS Naturals

CONSTANTS
    EU, US  \* the two regions; the cfg makes them model values

Regions == {EU, US}

VARIABLES
    pending \* pending[r] is TRUE while region r's queue holds a batch

vars == << pending >>

TypeOK == pending \in [Regions -> BOOLEAN]

Init == pending = [r \in Regions |-> FALSE]

\* Mail arrives for region r. Nobody has to send mail.
Enqueue(r) ==
    /\ pending[r] = FALSE
    /\ pending' = [pending EXCEPT ![r] = TRUE]

\* The relay worker forwards region r's batch.
Forward(r) ==
    /\ pending[r] = TRUE
    /\ pending' = [pending EXCEPT ![r] = FALSE]

Next ==
    \/ \E r \in Regions : Enqueue(r)
    \/ \E r \in Regions : Forward(r)

Spec == Init /\ [][Next]_vars

\* The relay never stalls: if forwarding is possible, it happens.
LiveSpec ==
    /\ Spec
    /\ WF_vars(\E r \in Regions : Forward(r))

\* Every batch that is queued is eventually forwarded.
Delivered == \A r \in Regions : pending[r] ~> (pending[r] = FALSE)

\* Witness: both regions have mail waiting at once.
BothWaiting == \A r \in Regions : pending[r]
=============================================================================
