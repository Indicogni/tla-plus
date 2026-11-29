\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE WorkQueue ------------------------------
(* A work queue as its users see it: a fixed set of tasks to do, the one
   worker whose output was kept for each finished task, and the tasks that
   were withdrawn before anyone finished them. One step finishes a task, or
   withdraws one, once. No leases, no clocks, no crashes. *)
EXTENDS Naturals

CONSTANTS
    Workers,    \* the cfg of the board that maps onto this uses {w1, w2}
    Tasks       \* the same board's cfg uses {t1, t2}

VARIABLES
    todo,       \* tasks neither finished nor withdrawn
    finished,   \* pairs << task, worker >>: whose output each finished task kept
    withdrawn   \* tasks withdrawn unfinished

TypeOK ==
    /\ todo \subseteq Tasks
    /\ finished \subseteq Tasks \X Workers
    /\ withdrawn \subseteq Tasks

Init ==
    /\ todo = Tasks
    /\ finished = {}
    /\ withdrawn = {}

\* Worker w finishes task t. The task leaves the queue, and w's output is kept.
Finish(w, t) ==
    /\ t \in todo
    /\ todo' = todo \ {t}
    /\ finished' = finished \cup {<< t, w >>}
    /\ UNCHANGED withdrawn

\* Task t is withdrawn before anyone finishes it.
Withdraw(t) ==
    /\ t \in todo
    /\ todo' = todo \ {t}
    /\ withdrawn' = withdrawn \cup {t}
    /\ UNCHANGED finished

Next ==
    \/ \E w \in Workers, t \in Tasks : Finish(w, t)
    \/ \E t \in Tasks : Withdraw(t)

Spec == Init /\ [][Next]_<< todo, finished, withdrawn >>
=============================================================================
