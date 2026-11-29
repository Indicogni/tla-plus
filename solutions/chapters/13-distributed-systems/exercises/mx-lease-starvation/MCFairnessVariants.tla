\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE MCFairnessVariants -------------------------
(* Evidence for EXPLAIN.md: two other fairness assumptions. ReleaseFair puts
   weak fairness on Release instead of on Tick; NextFair adds WF_vars(Next)
   to the solution's strong fairness on Acquire. *)
EXTENDS FairLease

ReleaseFairSpec ==
    /\ Spec
    /\ \A c \in Clients : WF_vars(Release(c)) /\ SF_vars(Acquire(c))

NextFairSpec ==
    /\ Spec
    /\ WF_vars(Next)
    /\ \A c \in Clients : SF_vars(Acquire(c))
=============================================================================
