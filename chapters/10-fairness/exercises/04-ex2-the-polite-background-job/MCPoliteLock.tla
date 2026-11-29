\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCPoliteLock -----------------------------
(* The course's checks of HonestSpec, from above and from below.
   CeilingSpec is the most this system may assume: weak fairness on taking
   and releasing the lock, which is what a preemptive time-slicing scheduler
   without strict priorities is designed to give, and nothing at all on
   asking for it, because nobody has to want the lock. MCPoliteLock.cfg
   checks that every behavior of CeilingSpec satisfies your HonestSpec.
   ANoStarve is the floor: B is polite, so only missing fairness can keep
   the foreground process A waiting. MCPoliteLock.floor.cfg checks it under
   your HonestSpec. Leave this file as it is. *)
EXTENDS PoliteLock

CeilingSpec ==
    /\ Spec
    /\ \A p \in Procs : WF_vars(Acquire(p))
    /\ \A p \in Procs : WF_vars(Release(p))

ANoStarve == (pc[A] = "waiting") ~> (pc[A] = "cs")
=============================================================================
