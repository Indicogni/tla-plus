\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE RetryQueue ------------------------------
(* The bounded retry queue from 15-01, with one frame missing from Ack. A
   worker takes a job, tries it, and acknowledges it or reports a failure;
   a failed job is retried until it has used MaxAttempts tries, then
   dead-lettered. It abstracts away workers, payloads and ordering. *)
EXTENDS Naturals

CONSTANTS
    Jobs,           \* job ids; the cfg uses {j1, j2}: two jobs can be in
                    \* different places at once, which one job cannot show
    MaxAttempts     \* tries per job; the cfg uses 2, so a job can fail once,
                    \* be retried, and then either succeed or fail for good

VARIABLES
    pending,        \* jobs waiting for a worker
    inflight,       \* jobs a worker is trying now
    done,           \* jobs acknowledged
    dead,           \* jobs that used every attempt and failed
    attempts        \* attempts[j]: how many times j has been handed out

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

\* A worker takes job j and starts an attempt.
Deliver(j) ==
    /\ j \in pending
    /\ pending' = pending \ {j}
    /\ inflight' = inflight \cup {j}
    /\ attempts' = [attempts EXCEPT ![j] = @ + 1]
    /\ UNCHANGED << done, dead >>

\* The attempt succeeded.
\* >>> GAP g1 (warm-up): say what Ack leaves unchanged. TLC names what is missing.
Ack(j) ==
    /\ j \in inflight
    /\ inflight' = inflight \ {j}
    /\ done' = done \cup {j}
    /\ UNCHANGED << pending, dead >>         \* GAP
\* <<< GAP g1

\* The attempt failed and j has tries left: back to the queue.
Retry(j) ==
    /\ j \in inflight
    /\ attempts[j] < MaxAttempts
    /\ inflight' = inflight \ {j}
    /\ pending' = pending \cup {j}
    /\ UNCHANGED << done, dead, attempts >>

\* The attempt failed and that was the last try: dead-letter it.
GiveUp(j) ==
    /\ j \in inflight
    /\ attempts[j] = MaxAttempts
    /\ inflight' = inflight \ {j}
    /\ dead' = dead \cup {j}
    /\ UNCHANGED << pending, done, attempts >>

\* Every job is acknowledged or dead-lettered: nothing is left to do.
Settled == done \cup dead = Jobs

\* The queue has finished. Stopping here is intended, so the spec says so
\* with an explicit step that changes nothing, instead of turning off TLC's
\* deadlock check, which would also hide a queue that gets stuck.
Finished ==
    /\ Settled
    /\ UNCHANGED vars

Next ==
    \/ \E j \in Jobs : Deliver(j)
    \/ \E j \in Jobs : Ack(j)
    \/ \E j \in Jobs : Retry(j)
    \/ \E j \in Jobs : GiveUp(j)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* Every job is in exactly one place.
NoLostJob == pending \cup inflight \cup done \cup dead = Jobs
NoDoubleDelivery == pending \cap inflight = {}

\* No job is handed out more often than the budget allows.
AttemptsBounded == \A j \in Jobs : attempts[j] <= MaxAttempts

\* A job is dead-lettered only after its last attempt.
DeadOnlyAfterLast == \A j \in dead : attempts[j] = MaxAttempts

\* attempts[j] counts hand-outs: only a delivery changes it, and by one.
OnlyDeliveryCounts ==
    [][\A j \in Jobs : attempts'[j] # attempts[j] =>
                         j \in pending /\ attempts'[j] = attempts[j] + 1]_attempts

\* Witnesses: a job that failed once and was then acknowledged, and a job
\* that used every attempt and was dead-lettered.
RetriedThenDone == \E j \in done : attempts[j] = MaxAttempts
DeadLettered == dead # {}
=============================================================================
