\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCScoreFeed ------------------------------
(* The course's check of your Show, with Updates = 3. Each "Never" claim
   below says that a state is never reached, and only an out-of-order
   arrival, which a set network allows, reaches it. A phone that "takes
   whichever update arrives" must be able to break both claims, and must
   satisfy AnyUpdateCanArrive and ShowsArrived. Leave this file as it is. *)
EXTENDS ScoreFeed

\* In every state, each update in flight can be the next one the phone takes.
AnyUpdateCanArrive ==
    \A u \in inFlight :
        ENABLED (Show /\ showing' = u /\ inFlight' = inFlight \ {u})

\* Every step of the phone takes an update that is in flight, shows it, and
\* removes it from the network: the phone shows nothing that has not arrived.
ShowsArrived ==
    [][sent' = sent => showing' \in inFlight /\ inFlight' = inFlight \ {showing'}]_vars

\* The phone never shows update 2 while updates 1 and 3 are both in flight.
NeverMiddleFirst == ~(showing = 2 /\ inFlight = {1, 3})

\* The phone never shows the oldest update after the newest one was taken,
\* while the middle one is still in flight.
NeverOldestLast == ~(sent = 3 /\ showing = 1 /\ inFlight = {2})
=============================================================================
