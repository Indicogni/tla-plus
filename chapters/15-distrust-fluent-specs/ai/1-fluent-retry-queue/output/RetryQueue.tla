\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE RetryQueue ------------------------------
(* Bounded retry queue.

   Jobs move pending -> inflight -> done. A failed attempt is requeued
   until the job has used MaxAttempts attempts, after which it is moved to
   the dead-letter set. The four sets partition Jobs at all times. *)
EXTENDS Naturals

CONSTANTS
    Jobs,           \* set of job identifiers
    MaxAttempts     \* attempts allowed per job

VARIABLES pending, inflight, done, dead, attempts

vars == << pending, inflight, done, dead, attempts >>

TypeOK ==
    /\ pending \subseteq Jobs
    /\ inflight \subseteq Jobs
    /\ done \subseteq Jobs
    /\ dead \subseteq Jobs
    /\ attempts \in [Jobs -> Nat]

Init ==
    /\ pending = Jobs
    /\ inflight = {}
    /\ done = {}
    /\ dead = {}
    /\ attempts = [j \in Jobs |-> 0]

\* Hand job j to a worker.
Deliver(j) ==
    /\ j \in pending
    /\ pending' = pending \ {j}
    /\ inflight' = inflight \cup {j}
    /\ attempts' = [attempts EXCEPT ![j] = @ + 1]
    /\ UNCHANGED << done, dead >>

\* The worker acknowledges j.
Ack(j) ==
    /\ j \in inflight
    /\ inflight' = inflight \ {j}
    /\ done' = done \cup {j}
    /\ UNCHANGED << pending, dead, attempts >>

\* Put j back on the queue; nothing else changes.
Requeue(j) ==
    /\ pending' = pending \cup {j}
    /\ UNCHANGED << inflight, done, dead, attempts >>

\* Move j to the dead-letter set.
DeadLetter(j) ==
    /\ inflight' = inflight \ {j}
    /\ dead' = dead \cup {j}
    /\ UNCHANGED << pending, done, attempts >>

\* The worker reports a failure: retry while attempts remain.
Fail(j) ==
    /\ j \in inflight
    /\ IF attempts[j] < MaxAttempts THEN Requeue(j) ELSE DeadLetter(j)

Settled == done \cup dead = Jobs

\* Terminal state: all jobs settled.
Finished ==
    /\ Settled
    /\ UNCHANGED vars

Next ==
    \/ \E j \in Jobs : Deliver(j)
    \/ \E j \in Jobs : Ack(j)
    \/ \E j \in Jobs : Fail(j)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Safety: the four sets partition Jobs.
NoLostJob == pending \cup inflight \cup done \cup dead = Jobs
NoDoubleDelivery == pending \cap inflight = {}
AttemptsBounded == \A j \in Jobs : attempts[j] <= MaxAttempts

\* Witness: the run reaches a state where every job is settled.
AllSettled == Settled
=============================================================================
