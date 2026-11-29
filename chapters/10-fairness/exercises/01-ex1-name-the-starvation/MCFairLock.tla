\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCFairLock ------------------------------
(* The course's second check of your NoStarvation. LopsidedSpec gives B
   strong fairness on Acquire and A only weak fairness, so B always gets in
   and A can be starved. A claim about every waiting process must fail here;
   a claim about B alone would pass. Leave this file as it is. *)
EXTENDS FairLock

LopsidedSpec ==
    /\ Spec
    /\ SF_vars(Acquire(B))
    /\ WF_vars(Acquire(A))
    /\ \A p \in Procs : WF_vars(Release(p))
=============================================================================
