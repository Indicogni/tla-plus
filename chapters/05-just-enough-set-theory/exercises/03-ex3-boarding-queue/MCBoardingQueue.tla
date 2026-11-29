\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCBoardingQueue --------------------------
(* The course's own check of your NoDuplicates and BoardedLeftQueue. Each
   cfg runs a broken gate that starts empty and has one bug: DupSpec lets a
   passenger who is already queueing join again, and StickySpec boards the
   passenger at the front without taking them out of the queue. An invariant
   that states its requirement must fail on the gate that breaks it. One
   that passes there checks less than it says. Leave this file as it is. *)
EXTENDS BoardingQueue

MCInit ==
    /\ queue = << >>
    /\ boarded = {}

\* Join without the "already queueing" guard.
DupJoin(p) ==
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
=============================================================================
