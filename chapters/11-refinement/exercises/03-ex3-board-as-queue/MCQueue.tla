\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE MCQueue -------------------------------
(* The course's check of the other side of your Queue. MCTaskBoard.grader.cfg
   checks that the board refines your Queue; the board only ever takes the
   oldest open task, so an intent that lets a worker take any waiting task
   passes there too. Here your Queue runs alone, with no board, and must keep
   a queue's discipline. Leave this file as it is. *)
EXTENDS Queue

\* Your TypeOK must also rule something out. Each instance below is your
\* Queue with its variables replaced by one state of the wrong type: None
\* waiting in the queue, and every worker holding a worker instead of a task.
NoneWaiting == INSTANCE Queue WITH q <- << None >>,
                                   holding <- [w \in Workers |-> None]
WorkerHeld == INSTANCE Queue WITH q <- << >>,
                                  holding <- [w \in Workers |-> w]

TypeOKRejectsWrongTypes == ~NoneWaiting!TypeOK /\ ~WorkerHeld!TypeOK

\* No task waits twice, no task waits while a worker holds it, and no task
\* is held by two workers.
OneCopyOfEachTask ==
    /\ \A i, j \in 1..Len(q) : i # j => q[i] # q[j]
    /\ \A w \in Workers, i \in 1..Len(q) : holding[w] # q[i]
    /\ \A w, x \in Workers : (w # x /\ holding[w] # None) => holding[x] # holding[w]

\* A task joins at the back: when the queue grows, what was there stays in
\* front, in the same order.
JoinsAtBack == [][Len(q') > Len(q) => SubSeq(q', 1, Len(q)) = q]_vars

\* Only the front leaves, and a worker that held nothing now holds it.
FrontLeaves ==
    [][Len(q') < Len(q) =>
         /\ q' = Tail(q)
         /\ \E w \in Workers : holding[w] = None /\ holding'[w] = Head(q)]_vars
=============================================================================
