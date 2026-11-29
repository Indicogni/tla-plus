\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCNaiveMutex ----------------------------
(* The course's own check of your MutualExclusion: a safe mutex built from
   attempt 1's variables and labels. A process raises its flag first, goes in
   only once the other flag is down, and may lower its flag and start again
   while it waits at the door. Each step reads or writes one flag. It never
   lets both in, and a process at the door can always step back, so it never
   deadlocks. A process can wait at "check" or at "set" while the other is
   inside, and its flag is already up at "set", so a claim that forbids
   either forbids something a safe mutex does. Leave this file as it is. *)
EXTENDS NaiveMutex

\* Raise your flag before you look.
RaiseFirst(p) ==
    /\ pc[p] = "check"
    /\ flag' = [flag EXCEPT ![p] = TRUE]
    /\ pc' = [pc EXCEPT ![p] = "set"]

\* The other flag is down: go in. Your own flag is already up.
GoIn(p) ==
    /\ pc[p] = "set"
    /\ ~flag[Other(p)]
    /\ pc' = [pc EXCEPT ![p] = "inside"]
    /\ UNCHANGED flag

\* Lower your flag and start again.
StepBack(p) ==
    /\ pc[p] = "set"
    /\ flag' = [flag EXCEPT ![p] = FALSE]
    /\ pc' = [pc EXCEPT ![p] = "check"]

SafeNext ==
    \/ \E p \in Procs :
        \/ Want(p)
        \/ RaiseFirst(p)
        \/ GoIn(p)
        \/ StepBack(p)
        \/ Exit(p)
        \/ Leave(p)
    \/ Finished

SafeSpec == Init /\ [][SafeNext]_vars

\* Witness: one process is inside while the other is at the first look.
InsideWhileOtherWaits == \E p \in Procs : pc[p] = "inside" /\ pc[Other(p)] = "check"

\* Witness: one process is inside while the other waits at "set", flag up.
InsideWhileOtherAtSet == \E p \in Procs : pc[p] = "inside" /\ pc[Other(p)] = "set"
=============================================================================
