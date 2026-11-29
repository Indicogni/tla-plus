\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCNaiveMutex ----------------------------
(* The course's own check of your MutualExclusion. It runs attempt 1 with
   the second look and the flag-raising glued into one indivisible step at
   "set", the way a hardware test-and-set instruction would do them. That
   mutex is safe, and processes really do get in, so a MutualExclusion that
   states the requirement must pass here. A process can wait at "check" or
   at "set" while the other is inside, so a claim that also forbids those
   forbids something a safe mutex does. Leave this file as it is. *)
EXTENDS NaiveMutex

\* The first look no longer decides anything: go on to "set" either way.
LookAhead(p) ==
    /\ pc[p] = "check"
    /\ pc' = [pc EXCEPT ![p] = "set"]
    /\ UNCHANGED flag

\* Look and raise in one step: no other step can come between them. While
\* the other flag is up, the process waits at "set".
TestAndSet(p) ==
    /\ pc[p] = "set"
    /\ ~flag[Other(p)]
    /\ flag' = [flag EXCEPT ![p] = TRUE]
    /\ pc' = [pc EXCEPT ![p] = "inside"]

AtomicNext ==
    \/ \E p \in Procs :
        \/ Want(p)
        \/ LookAhead(p)
        \/ TestAndSet(p)
        \/ Exit(p)
        \/ Leave(p)
    \/ Finished

AtomicSpec == Init /\ [][AtomicNext]_vars

\* Witness: one process is inside while the other is at the first look.
InsideWhileOtherWaits == \E p \in Procs : pc[p] = "inside" /\ pc[Other(p)] = "check"

\* Witness: one process is inside while the other waits at "set".
InsideWhileOtherAtSet == \E p \in Procs : pc[p] = "inside" /\ pc[Other(p)] = "set"
=============================================================================
