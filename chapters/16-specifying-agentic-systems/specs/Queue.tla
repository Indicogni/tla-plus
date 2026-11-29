\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE Queue --------------------------------
(* The simplest task board there is: a set of tasks still to do, and for each
   finished task the one worker whose output was kept. One step finishes one
   task, once. No leases, no clocks, no crashes. *)
EXTENDS Naturals

CONSTANTS
    Workers,    \* the cfg of the board that maps onto this uses {w1, w2}
    Tasks       \* the same board's cfg uses {t1, t2}

VARIABLES
    pending,    \* tasks not finished yet
    done        \* pairs << task, worker >>: whose output each finished task kept

TypeOK ==
    /\ pending \subseteq Tasks
    /\ done \subseteq Tasks \X Workers

Init ==
    /\ pending = Tasks
    /\ done = {}

\* Worker w finishes task t. The task leaves the queue, and w's output is kept.
Finish(w, t) ==
    /\ t \in pending
    /\ pending' = pending \ {t}
    /\ done' = done \cup {<< t, w >>}

Next == \E w \in Workers, t \in Tasks : Finish(w, t)

Spec == Init /\ [][Next]_<< pending, done >>
=============================================================================
