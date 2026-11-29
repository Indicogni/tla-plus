\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCScoreFeed ------------------------------
(* The course's check of your Show, with Updates = 3. Each claim below names
   an arrival order that a set network allows. A phone that "takes whichever
   update arrives" must be able to break both claims. Leave this file as
   it is. *)
EXTENDS ScoreFeed

\* All three updates in flight, and the phone never takes the middle one first.
NeverMiddleFirst == ~(showing = 2 /\ inFlight = {1, 3})

\* The phone never shows the oldest update after the newest one was taken,
\* while the middle one is still in flight.
NeverOldestLast == ~(sent = 3 /\ showing = 1 /\ inFlight = {2})
=============================================================================
