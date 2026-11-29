\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCQueueLock ------------------------------
(* Course-written evidence for ANSWER.md, not AI output. Two claims the answer
   makes are checked here. First: each fairness conjunct is needed; without
   weak fairness on Acquire a waiting process can starve. Second: the queue
   is what makes weak fairness enough; let any waiting process take a free
   lock and the same weak fairness no longer prevents starvation. *)
EXTENDS QueueLock

\* Weak fairness on Release only.
NoAcquireFairSpec ==
    /\ Init
    /\ [][Next]_vars
    /\ \A p \in Procs : WF_vars(Release(p))

\* Any waiting process may take a free lock and leave the queue.
JumpAcquire(p) ==
    /\ pc[p] = "waiting"
    /\ lock = FALSE
    /\ pc' = [pc EXCEPT ![p] = "cs"]
    /\ queue' = SelectSeq(queue, LAMBDA q : q # p)
    /\ lock' = TRUE

JumpNext ==
    \/ \E p \in Procs : Request(p)
    \/ \E p \in Procs : JumpAcquire(p)
    \/ \E p \in Procs : Release(p)

JumpSpec ==
    /\ Init
    /\ [][JumpNext]_vars
    /\ \A p \in Procs : WF_vars(JumpAcquire(p))
    /\ \A p \in Procs : WF_vars(Release(p))
=============================================================================
