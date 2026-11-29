\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE LostAcquire ------------------------------
(* FairLock after a bad merge: Acquire fell out of Next, but the fairness
   conjuncts still name it. Fairness on an action that is not part of Next is
   no longer an assumption about scheduling; it can rule out behaviors the
   system really has. *)
EXTENDS FairLock

\* The merged Next: Acquire is missing.
MergedNext ==
    \/ \E p \in Procs : Request(p)
    \/ \E p \in Procs : Release(p)

MergedSpec ==
    /\ Init
    /\ [][MergedNext]_vars
    /\ \A p \in Procs : WF_vars(Acquire(p))
    /\ \A p \in Procs : WF_vars(Release(p))

\* True in every behavior of MergedSpec: the fairness on the missing Acquire
\* forbids every behavior in which A asks. TLC's invariant check, which builds
\* the state graph without the fairness, still reports it violated.
ANeverWaits == pc[A] # "waiting"
=============================================================================
