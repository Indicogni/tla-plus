\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE RetryQueue ------------------------------
(* The repaired RetryQueue from 15-ai1. Requeue now takes the job out of
   inflight as it puts it back in pending, and the cfg is big enough to run
   both branches of Fail. Otherwise the AI's spec, unchanged. *)
EXTENDS Naturals

CONSTANTS
    Jobs,           \* set of job identifiers; the cfg uses {j1, j2}
    MaxAttempts     \* attempts allowed per job; the cfg uses 2, the
                    \* smallest value at which a failed job is retried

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

Deliver(j) ==
    /\ j \in pending
    /\ pending' = pending \ {j}
    /\ inflight' = inflight \cup {j}
    /\ attempts' = [attempts EXCEPT ![j] = @ + 1]
    /\ UNCHANGED << done, dead >>

Ack(j) ==
    /\ j \in inflight
    /\ inflight' = inflight \ {j}
    /\ done' = done \cup {j}
    /\ UNCHANGED << pending, dead, attempts >>

\* Put j back on the queue: it leaves inflight as it enters pending.
Requeue(j) ==
    /\ inflight' = inflight \ {j}
    /\ pending' = pending \cup {j}
    /\ UNCHANGED << done, dead, attempts >>

DeadLetter(j) ==
    /\ inflight' = inflight \ {j}
    /\ dead' = dead \cup {j}
    /\ UNCHANGED << pending, done, attempts >>

Fail(j) ==
    /\ j \in inflight
    /\ IF attempts[j] < MaxAttempts THEN Requeue(j) ELSE DeadLetter(j)

Settled == done \cup dead = Jobs

Finished ==
    /\ Settled
    /\ UNCHANGED vars

Next ==
    \/ \E j \in Jobs : Deliver(j)
    \/ \E j \in Jobs : Ack(j)
    \/ \E j \in Jobs : Fail(j)
    \/ Finished

Spec == Init /\ [][Next]_vars

NoLostJob == pending \cup inflight \cup done \cup dead = Jobs
NoDoubleDelivery == pending \cap inflight = {}
AttemptsBounded == \A j \in Jobs : attempts[j] <= MaxAttempts

\* Witnesses: every job settled, and a job that was retried and then done.
\* The second needs the retry branch of Fail, which MaxAttempts = 1 never runs.
AllSettled == Settled
Retried == \E j \in done : attempts[j] > 1
=============================================================================
