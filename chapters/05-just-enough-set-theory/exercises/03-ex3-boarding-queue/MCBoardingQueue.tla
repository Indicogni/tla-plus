\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCBoardingQueue --------------------------
(* The course's own checks of your gate. Two cfgs run a broken gate that
   starts empty and has one bug: DupSpec lets a passenger join again unless
   they are already at the back of the queue, and StickySpec boards the
   passenger at the front without taking them out of the queue. An invariant
   that states its requirement must fail on the gate that breaks it; one
   that passes there checks less than it says. The third cfg runs your own
   Spec and checks StopsOnlyWhenDone, that the gate may stop only once
   everyone has boarded, and BackInFrontOut, that the queue is served in
   order. Leave this file as it is. *)
EXTENDS BoardingQueue

MCInit ==
    /\ queue = << >>
    /\ boarded = {}

\* Join that checks only the back of the queue for p. Its cfg allows a queue
\* of three, so p can join again with someone between the two places.
DupJoin(p) ==
    /\ IF queue = << >> THEN TRUE ELSE queue[Len(queue)] # p
    /\ p \notin boarded
    /\ Len(queue) < MaxQueue
    /\ queue' = Append(queue, p)
    /\ UNCHANGED boarded

\* A correct Board, for DupSpec.
GoodBoard ==
    /\ queue # << >>
    /\ boarded' = boarded \cup {Head(queue)}
    /\ queue' = Tail(queue)

\* A correct Join, for StickySpec.
GoodJoin(p) ==
    /\ p \notin {queue[i] : i \in 1..Len(queue)}
    /\ p \notin boarded
    /\ Len(queue) < MaxQueue
    /\ queue' = Append(queue, p)
    /\ UNCHANGED boarded

\* Board that forgets to take the passenger out of the queue.
StickyBoard ==
    /\ queue # << >>
    /\ boarded' = boarded \cup {Head(queue)}
    /\ UNCHANGED queue

DupNext ==
    \/ \E p \in Passengers : DupJoin(p)
    \/ GoodBoard

StickyNext ==
    \/ \E p \in Passengers : GoodJoin(p)
    \/ StickyBoard

DupSpec == MCInit /\ [][DupNext]_vars
StickySpec == MCInit /\ [][StickyNext]_vars

\* Nothing more can happen only when everyone has boarded. With deadlock
\* checking off, this is what still catches a gate that gets stuck early.
StopsOnlyWhenDone == AllBoarded \/ ENABLED Next

\* Every step either puts one passenger at the back of the queue and boards
\* nobody, or takes the passenger at the front off the queue and boards
\* exactly them. A gate that boards from the back, lets someone in at the
\* front, or boards the whole queue at once breaks it.
BackInFrontOut ==
    [][ \/ /\ \E p \in Passengers : queue' = Append(queue, p)
           /\ boarded' = boarded
        \/ /\ queue # << >>
           /\ queue' = Tail(queue)
           /\ boarded' = boarded \cup {Head(queue)} ]_vars
=============================================================================
