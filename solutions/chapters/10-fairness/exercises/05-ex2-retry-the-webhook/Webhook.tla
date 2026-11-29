\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Webhook -------------------------------
(* A shop's server tells a partner's server about an order by sending a
   webhook: an HTTP request over a network that can lose it. The partner
   answers the first request it receives with a confirmation. The shop
   sends the request again whenever its retry timer fires with no
   confirmation. It abstracts away the timer's length, the confirmation's own
   trip back and every order but one. *)
EXTENDS Naturals

VARIABLES
    fired,      \* TRUE once the order event has happened
    inflight,   \* TRUE while a request is on its way to the partner
    confirmed   \* TRUE once the partner has confirmed the order

vars == << fired, inflight, confirmed >>

TypeOK ==
    /\ fired \in BOOLEAN
    /\ inflight \in BOOLEAN
    /\ confirmed \in BOOLEAN

Init ==
    /\ fired = FALSE
    /\ inflight = FALSE
    /\ confirmed = FALSE

\* The order event happens and the first request goes out. Nothing forces
\* an order.
Fire ==
    /\ fired = FALSE
    /\ fired' = TRUE
    /\ inflight' = TRUE
    /\ UNCHANGED confirmed

\* The request reaches the partner, which confirms the order.
Deliver ==
    /\ inflight = TRUE
    /\ inflight' = FALSE
    /\ confirmed' = TRUE
    /\ UNCHANGED fired

\* >>> GAP g1 (core): the network loses the request in flight. Say it with an action.
Lose ==
    /\ inflight = TRUE
    /\ inflight' = FALSE
    /\ UNCHANGED << fired, confirmed >>
\* <<< GAP g1

\* >>> GAP g2 (core): the retry timer fires: the order event has happened, no request is in flight, nothing is confirmed yet, so the shop sends the request again.
Retry ==
    /\ fired = TRUE
    /\ inflight = FALSE
    /\ confirmed = FALSE
    /\ inflight' = TRUE
    /\ UNCHANGED << fired, confirmed >>
\* <<< GAP g2

Next ==
    \/ Fire
    \/ Deliver
    \/ Lose
    \/ Retry

Spec == Init /\ [][Next]_vars

\* >>> GAP g3 (core): the fairness that makes Confirmed hold. The network need not lose anything, and nothing has to make an order happen.
\* No fairness on Lose (the network need not lose anything) or on Fire
\* (nothing has to make an order happen).
LiveSpec ==
    /\ Spec
    \* Strong: every loss disables Deliver and every retry enables it again.
    \* Kept by a network that drops requests now and then, not every copy for
    \* ever; broken by a partner that is down for good, or a partition that
    \* never heals.
    /\ SF_vars(Deliver)
    \* Weak: once a request is lost, Retry stays enabled until it happens.
    \* Kept by the shop's retry timer, which keeps firing while the order is
    \* unconfirmed; broken by a crashed shop server or a retry budget that
    \* runs out.
    /\ WF_vars(Retry)
\* <<< GAP g3

\* Liveness: once the order event happens, the partner eventually confirms it.
Confirmed == fired ~> confirmed

\* Witness: a request was lost before the partner confirmed anything.
LostRequest == fired /\ ~inflight /\ ~confirmed
=============================================================================
