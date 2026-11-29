\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------------- MODULE Queue ---------------------------------
(* The intent of a work queue: tasks join the back, a free worker takes the
   front, and a worker finishes the task it holds. It abstracts away the
   board, statuses, logs and how a worker learns what it took. *)
EXTENDS Naturals, Sequences

CONSTANTS
    Tasks,      \* the tasks; the cfg uses three model values
    Workers,    \* the workers; the cfg uses two model values
    None        \* a model value: "no task"

VARIABLES
    q,          \* the tasks waiting, front first
    holding     \* the task each worker holds, or None

vars == << q, holding >>

\* >>> GAP g1 (stretch): q is a sequence of tasks; holding maps each worker to a task or None.
TypeOK ==
    /\ q \in Seq(Tasks)
    /\ holding \in [Workers -> Tasks \cup {None}]
\* <<< GAP g1

\* >>> GAP g2 (stretch): nothing waits and nobody holds anything.
Init ==
    /\ q = << >>
    /\ holding = [w \in Workers |-> None]
\* <<< GAP g2

\* >>> GAP g3 (stretch): task t, neither waiting nor held, joins the back of the queue.
Enqueue(t) ==
    /\ \A i \in 1..Len(q) : q[i] # t
    /\ \A w \in Workers : holding[w] # t
    /\ q' = Append(q, t)
    /\ UNCHANGED holding
\* <<< GAP g3

\* >>> GAP g4 (stretch): a worker holding nothing takes the task at the front.
Dequeue(w) ==
    /\ holding[w] = None
    /\ q # << >>
    /\ holding' = [holding EXCEPT ![w] = Head(q)]
    /\ q' = Tail(q)
\* <<< GAP g4

\* >>> GAP g5 (stretch): a worker finishes the task it holds.
Complete(w) ==
    /\ holding[w] # None
    /\ holding' = [holding EXCEPT ![w] = None]
    /\ UNCHANGED q
\* <<< GAP g5

Next ==
    \/ \E t \in Tasks : Enqueue(t)
    \/ \E w \in Workers : Dequeue(w)
    \/ \E w \in Workers : Complete(w)

Spec == Init /\ [][Next]_vars

\* Used by the course's witnesses: two tasks wait at once, two are held at once.
TwoWaiting == Len(q) = 2
TwoHeld == \A w \in Workers : holding[w] # None
=============================================================================
