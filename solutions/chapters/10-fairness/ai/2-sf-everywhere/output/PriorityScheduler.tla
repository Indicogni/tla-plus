\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE PriorityScheduler ---------------------------
(* A one-CPU scheduler with two priority classes. The interactive client
   submits high-priority jobs, one at a time; the batch client submits
   low-priority jobs, one at a time. When the CPU is free it runs a ready
   high job if there is one, and a low job only when no high job is ready.

   - highReady, lowReady: a job of that class is waiting
   - running:             "none", "high" or "low" *)
EXTENDS Naturals

VARIABLES highReady, lowReady, running

vars == << highReady, lowReady, running >>

TypeOK ==
    /\ highReady \in BOOLEAN
    /\ lowReady \in BOOLEAN
    /\ running \in {"none", "high", "low"}

Init ==
    /\ highReady = FALSE
    /\ lowReady = FALSE
    /\ running = "none"

\* Each client submits its next job only after the previous one has run.
SubmitHigh ==
    /\ highReady = FALSE
    /\ running # "high"
    /\ highReady' = TRUE
    /\ UNCHANGED << lowReady, running >>

SubmitLow ==
    /\ lowReady = FALSE
    /\ running # "low"
    /\ lowReady' = TRUE
    /\ UNCHANGED << highReady, running >>

RunHigh ==
    /\ highReady = TRUE
    /\ running = "none"
    /\ running' = "high"
    /\ highReady' = FALSE
    /\ UNCHANGED lowReady

\* Priority: a low job runs only when no high job is waiting.
RunLow ==
    /\ lowReady = TRUE
    /\ highReady = FALSE
    /\ running = "none"
    /\ running' = "low"
    /\ lowReady' = FALSE
    /\ UNCHANGED highReady

Finish ==
    /\ running # "none"
    /\ running' = "none"
    /\ UNCHANGED << highReady, lowReady >>

Next ==
    \/ SubmitHigh
    \/ SubmitLow
    \/ RunHigh
    \/ RunLow
    \/ Finish

\* Rewritten in review: the fairness the real system has. The scheduler
\* runs a job that stays runnable and finishes what it starts: weak fairness
\* on RunHigh, RunLow and Finish. Nothing forces the clients to submit.
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ WF_vars(RunHigh)
    /\ WF_vars(RunLow)
    /\ WF_vars(Finish)

\* Liveness: no job class starves.
HighRuns == highReady ~> (running = "high")
LowRuns == lowReady ~> (running = "low")

\* Witness: a low job waits while a high job runs.
LowWaits == lowReady /\ running = "high"
=============================================================================
