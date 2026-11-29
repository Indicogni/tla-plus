\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE FlakyLink -----------------------------
(* A client sends one request over a network that can lose it. After a
   loss the client sends again; once the request gets through, the client
   is done. It abstracts away the reply, timeouts and duplicates: a request
   is in flight, lost, or delivered. *)
EXTENDS Naturals

CONSTANT MaxLosses  \* the cfg uses 2: the network may lose the request
                    \* twice, so the client must retry more than once

VARIABLES
    inflight,   \* TRUE while a copy of the request is on the wire
    delivered,  \* TRUE once a copy has reached the server
    losses      \* copies lost so far

vars == << inflight, delivered, losses >>

TypeOK ==
    /\ inflight \in BOOLEAN
    /\ delivered \in BOOLEAN
    /\ losses \in 0..MaxLosses

Init ==
    /\ inflight = FALSE
    /\ delivered = FALSE
    /\ losses = 0

Send ==
    /\ ~inflight
    /\ ~delivered
    /\ inflight' = TRUE
    /\ UNCHANGED << delivered, losses >>

\* >>> GAP g1 (core): the network loses the copy in flight, but it loses at most MaxLosses copies in all. That bound is your assumption about the network.
Lose ==
    /\ inflight
    /\ TRUE                                  \* GAP
    /\ inflight' = FALSE
    /\ UNCHANGED << delivered, losses >>     \* GAP
\* <<< GAP g1

Deliver ==
    /\ inflight
    /\ inflight' = FALSE
    /\ delivered' = TRUE
    /\ UNCHANGED losses

\* The client has its answer and rests.
Finished ==
    /\ delivered
    /\ UNCHANGED vars

Next ==
    \/ Send
    \/ Lose
    \/ Deliver
    \/ Finished

Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

\* >>> GAP g2 (core): the request gets through, sooner or later.
EventuallyDelivered == TRUE                  \* GAP
\* <<< GAP g2

\* Witnesses. A copy is on the wire. And the client has retried after the
\* network lost every copy it may lose.
InFlight == inflight
LostEverything == losses = MaxLosses /\ inflight
=============================================================================
