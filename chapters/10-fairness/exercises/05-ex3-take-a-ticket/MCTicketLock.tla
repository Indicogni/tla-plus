\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCTicketLock ------------------------------
(* The course's checks of your ticket lock. CourseTypeOK, CourseMutex and
   CourseNoStarvation are the types and the requirements in the course's
   words, so a property you wrote cannot pass by being weaker. CeilingSpec is the most
   fairness you may assume: weak fairness on entering and leaving, and none
   on taking a ticket, because nobody has to want the lock. LooseSpec and
   NoLeaveSpec are broken on purpose, to test your own Mutex and
   NoStarvation: LooseSpec lets a waiting process enter without its number
   being served, and NoLeaveSpec drops the fairness on leaving. Leave this
   file as it is. *)
EXTENDS TicketLock

CourseTypeOK ==
    /\ pc \in [Procs -> {"idle", "waiting", "cs"}]
    /\ ticket \in [Procs -> 0..(Size - 1)]
    /\ nextTicket \in 0..(Size - 1)
    /\ serving \in 0..(Size - 1)

CourseMutex == \A p, q \in Procs : (pc[p] = "cs" /\ pc[q] = "cs") => p = q

CourseNoStarvation == \A p \in Procs : (pc[p] = "waiting") ~> (pc[p] = "cs")

CeilingSpec ==
    /\ Spec
    /\ \A p \in Procs : WF_vars(Enter(p))
    /\ \A p \in Procs : WF_vars(Leave(p))

\* A waiting process enters whatever number is being served.
LooseEnter(p) ==
    /\ pc[p] = "waiting"
    /\ pc' = [pc EXCEPT ![p] = "cs"]
    /\ UNCHANGED << ticket, nextTicket, serving >>

LooseSpec ==
    Init /\ [][\E p \in Procs : TakeTicket(p) \/ LooseEnter(p) \/ Leave(p)]_vars

\* Weak fairness on entering only: the process inside may stay for ever.
NoLeaveSpec ==
    /\ Spec
    /\ \A p \in Procs : WF_vars(Enter(p))
=============================================================================
