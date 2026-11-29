\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCFairLock ------------------------------
(* The course's second and third checks of your NoStarvation. LopsidedSpec
   gives B strong fairness on Acquire and A only weak fairness, so B always
   gets in and A can be starved. MirrorSpec swaps the two. A claim about
   every waiting process must fail under both; a claim about one process
   alone passes under one of them. Leave this file as it is. *)
EXTENDS FairLock

LopsidedSpec ==
    /\ Spec
    /\ SF_vars(Acquire(B))
    /\ WF_vars(Acquire(A))
    /\ \A p \in Procs : WF_vars(Release(p))

MirrorSpec ==
    /\ Spec
    /\ SF_vars(Acquire(A))
    /\ WF_vars(Acquire(B))
    /\ \A p \in Procs : WF_vars(Release(p))
=============================================================================
