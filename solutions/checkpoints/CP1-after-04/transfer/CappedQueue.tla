\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE CappedQueue ------------------------------
(* Evidence for transfer probe 2 of CP1: a counter of queued print jobs
   whose only action is an implication. Abstracted away: the jobs
   themselves, printers, and time. *)
EXTENDS Naturals

VARIABLE jobs \* print jobs waiting

TypeOK == jobs \in 0..3

Init == jobs = 0

\* Probe 2, word for word.
Queue == jobs < 3 => jobs' = jobs + 1

Next == Queue

Spec == Init /\ [][Next]_jobs
=============================================================================
