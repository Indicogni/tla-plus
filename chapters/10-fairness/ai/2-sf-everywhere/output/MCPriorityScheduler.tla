\* COURSE CHECK in an untrusted folder. The course wrote this file, not the assistant. Leave it as it is.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCPriorityScheduler --------------------------
(* The course's checks of a rewritten Spec. CeilingSpec is the most fairness
   this system may assume: weak fairness on what the scheduler does, which a
   preemptive scheduler is designed to give (still an assumption, and one a
   strict priority rule can break), and none on what the clients do, because
   nobody can make a client submit.
   MCPriorityScheduler.cfg checks that every behavior of CeilingSpec satisfies
   Spec, so the rewrite assumes no strong fairness and nothing about clients.
   MCPriorityScheduler.high.cfg checks that high jobs still run, and
   MCPriorityScheduler.floor.cfg that Spec still makes running a low job
   weakly fair, so the rewrite did not drop the fairness the scheduler
   really has. *)
EXTENDS PriorityScheduler

CeilingSpec ==
    /\ Init
    /\ [][Next]_vars
    /\ WF_vars(RunHigh)
    /\ WF_vars(RunLow)
    /\ WF_vars(Finish)

\* The floor: the scheduler's promise about low jobs, which a rewrite must keep.
LowFair == WF_vars(RunLow)
=============================================================================
