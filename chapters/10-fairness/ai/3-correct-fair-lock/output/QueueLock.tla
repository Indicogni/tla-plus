\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE QueueLock -------------------------------
(* A FIFO lock. A process that wants the lock joins the back of a queue;
   only the process at the front may take the lock, and only while it is
   free.

   - pc[p]:  "idle", "waiting" or "cs"
   - queue:  the waiting processes, front first
   - lock:   TRUE while some process holds the lock *)
EXTENDS Naturals, Sequences

CONSTANTS P1, P2, P3    \* three processes, so that the queue can hold two

Procs == {P1, P2, P3}

VARIABLES pc, queue, lock

vars == << pc, queue, lock >>

TypeOK ==
    /\ pc \in [Procs -> {"idle", "waiting", "cs"}]
    /\ queue \in Seq(Procs)
    /\ Len(queue) <= 3
    /\ lock \in BOOLEAN

Init ==
    /\ pc = [p \in Procs |-> "idle"]
    /\ queue = << >>
    /\ lock = FALSE

Request(p) ==
    /\ pc[p] = "idle"
    /\ pc' = [pc EXCEPT ![p] = "waiting"]
    /\ queue' = Append(queue, p)
    /\ UNCHANGED lock

Acquire(p) ==
    /\ pc[p] = "waiting"
    /\ lock = FALSE
    /\ queue # << >>
    /\ Head(queue) = p
    /\ pc' = [pc EXCEPT ![p] = "cs"]
    /\ queue' = Tail(queue)
    /\ lock' = TRUE

Release(p) ==
    /\ pc[p] = "cs"
    /\ pc' = [pc EXCEPT ![p] = "idle"]
    /\ lock' = FALSE
    /\ UNCHANGED queue

Next ==
    \/ \E p \in Procs : Request(p)
    \/ \E p \in Procs : Acquire(p)
    \/ \E p \in Procs : Release(p)

\* Weak fairness only, on Acquire and Release. No fairness on Request.
Spec ==
    /\ Init
    /\ [][Next]_vars
    /\ \A p \in Procs : WF_vars(Acquire(p))
    /\ \A p \in Procs : WF_vars(Release(p))

Mutex == \A p, q \in Procs : (pc[p] = "cs" /\ pc[q] = "cs") => p = q

NoStarvation == \A p \in Procs : (pc[p] = "waiting") ~> (pc[p] = "cs")

\* Witness: two processes queue behind the process that holds the lock.
TwoQueued == lock /\ Len(queue) = 2
=============================================================================
