\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE BoardingQueue ----------------------------
(* A boarding gate. Passengers join one queue, and the agent boards whoever
   is at the front. It abstracts away boarding groups, seats, bags and the
   aircraft itself. *)
EXTENDS Naturals, Sequences

CONSTANTS
    Passengers, \* everyone with a ticket; the cfg uses p1, p2 and p3, so the
                \* queue can hold someone at the front and someone behind
    MaxQueue    \* the longest the queue gets; the cfg uses 2, one fewer than
                \* the passengers, so the queue can be full while someone waits

VARIABLES
    queue,      \* the passengers waiting, as a sequence, front first
    boarded     \* the set of passengers already on board

vars == << queue, boarded >>

\* >>> GAP g1 (stretch): queue is a sequence of passengers, no longer than MaxQueue; boarded is a set of passengers.
TypeOK ==
    /\ queue \in Seq(Passengers)
    /\ Len(queue) <= MaxQueue
    /\ boarded \subseteq Passengers
\* <<< GAP g1

\* >>> GAP g2 (stretch): nobody is queueing and nobody has boarded.
Init ==
    /\ queue = << >>
    /\ boarded = {}
\* <<< GAP g2

\* >>> GAP g3 (stretch): passenger p joins the back of the queue, if p is not queueing, has not boarded, and the queue has room.
Join(p) ==
    /\ p \notin {queue[i] : i \in 1..Len(queue)}
    /\ p \notin boarded
    /\ Len(queue) < MaxQueue
    /\ queue' = Append(queue, p)
    /\ UNCHANGED boarded
\* <<< GAP g3

\* >>> GAP g4 (stretch): the passenger at the front of the queue boards.
Board ==
    /\ queue # << >>
    /\ boarded' = boarded \cup {Head(queue)}
    /\ queue' = Tail(queue)
\* <<< GAP g4

Next ==
    \/ \E p \in Passengers : Join(p)
    \/ Board

Spec == Init /\ [][Next]_vars

\* >>> GAP g5 (stretch): nobody appears in the queue twice.
NoDuplicates ==
    \A i, j \in 1..Len(queue) : i # j => queue[i] # queue[j]
\* <<< GAP g5

\* >>> GAP g6 (stretch): nobody who has boarded is still in the queue.
BoardedLeftQueue ==
    \A i \in 1..Len(queue) : queue[i] \notin boarded
\* <<< GAP g6

\* Witnesses, supplied. A full queue needs MaxQueue joins in a row; everyone
\* on board needs every passenger to join and board. Once everyone has
\* boarded nothing can happen, so the cfg must say why stopping is fine.
QueueFull == Len(queue) = MaxQueue
AllBoarded == boarded = Passengers
=============================================================================
