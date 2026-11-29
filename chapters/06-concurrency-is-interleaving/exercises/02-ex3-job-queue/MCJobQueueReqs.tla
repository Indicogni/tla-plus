\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCJobQueueReqs ---------------------------
(* The course's own check that your spec meets the requirements. It runs
   your Spec with NoJobTwice and NoJobLost, whatever your JobQueue.cfg
   checks, and with LetsGo: a worker holds a job only at "run", as the
   comment on job says. Leave this file as it is. *)
EXTENDS JobQueue

\* A worker holds a job only between taking it and running it.
LetsGo == \A w \in Workers : pc[w] # "run" => job[w] = 0
=============================================================================
