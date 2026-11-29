\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCJobQueueDrop ---------------------------
(* The course's own check of your NoJobLost. It runs your workers against a
   queue that can lose its first job before anyone takes it, as a queue
   with a bad eviction rule might. Every worker still goes home, and one
   job never runs. Your NoJobLost must report that. Leave this file as it
   is. *)
EXTENDS JobQueue

\* Before anything has been taken, the queue may drop its head.
DropFirst ==
    /\ Len(queue) = NumJobs
    /\ queue' = Tail(queue)
    /\ UNCHANGED << job, runs, pc >>

DropNext == Next \/ DropFirst

DropSpec == Init /\ [][DropNext]_vars
=============================================================================
