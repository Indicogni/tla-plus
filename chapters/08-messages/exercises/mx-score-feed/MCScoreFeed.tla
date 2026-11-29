\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCScoreFeed ------------------------------
(* The course's check of your Show, with Updates = 3. Each claim below says
   that a state is never reached, and only an out-of-order arrival, which a
   set network allows, reaches it. A phone that "takes whichever update
   arrives" must be able to break both claims. Leave this file as it is. *)
EXTENDS ScoreFeed

\* The phone never shows update 2 while updates 1 and 3 are both in flight.
NeverMiddleFirst == ~(showing = 2 /\ inFlight = {1, 3})

\* The phone never shows the oldest update after the newest one was taken,
\* while the middle one is still in flight.
NeverOldestLast == ~(sent = 3 /\ showing = 1 /\ inFlight = {2})
=============================================================================
