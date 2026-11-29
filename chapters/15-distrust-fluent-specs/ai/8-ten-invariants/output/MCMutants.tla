\* UNTRUSTED FOLDER. This file is course-written, not AI output: the course's check placed beside a canned AI fixture. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCMutants ------------------------------
(* The course's five hand mutants of RetryQueue, for judging the Kept you
   define in RetryQueueProps.tla. Each mutant changes one action in one
   realistic way. MCMutants.cfg checks Kept on the real queue, where it must
   pass; MCMutants.a.cfg to MCMutants.e.cfg check it on one mutant each,
   where it must fail. Leave this file and its cfgs as they are. *)
EXTENDS RetryQueueProps

\* Mutant a: a job is retried even after its last attempt.
RetryA(j) ==
    /\ j \in inflight
    /\ attempts[j] <= MaxAttempts
    /\ inflight' = inflight \ {j}
    /\ pending' = pending \cup {j}
    /\ UNCHANGED << done, dead, attempts >>

\* Mutant b: a job is dead-lettered after any failed attempt.
GiveUpB(j) ==
    /\ j \in inflight
    /\ inflight' = inflight \ {j}
    /\ dead' = dead \cup {j}
    /\ UNCHANGED << pending, done, attempts >>

\* Mutant c: a retried job goes back to the queue but stays in flight.
RetryC(j) ==
    /\ j \in inflight
    /\ attempts[j] < MaxAttempts
    /\ pending' = pending \cup {j}
    /\ UNCHANGED << inflight, done, dead, attempts >>

\* Mutant d: a job can be acknowledged while it is still waiting.
AckD(j) ==
    /\ j \in pending \cup inflight
    /\ inflight' = inflight \ {j}
    /\ done' = done \cup {j}
    /\ UNCHANGED << pending, dead, attempts >>

\* Mutant e: any job on its last attempt can be dead-lettered, even one
\* that is no longer in flight.
GiveUpE(j) ==
    /\ attempts[j] = MaxAttempts
    /\ inflight' = inflight \ {j}
    /\ dead' = dead \cup {j}
    /\ UNCHANGED << pending, done, attempts >>

NextA ==
    \/ \E j \in Jobs : Deliver(j)
    \/ \E j \in Jobs : Ack(j)
    \/ \E j \in Jobs : RetryA(j)
    \/ \E j \in Jobs : GiveUp(j)
    \/ Finished

NextB ==
    \/ \E j \in Jobs : Deliver(j)
    \/ \E j \in Jobs : Ack(j)
    \/ \E j \in Jobs : Retry(j)
    \/ \E j \in Jobs : GiveUpB(j)
    \/ Finished

NextC ==
    \/ \E j \in Jobs : Deliver(j)
    \/ \E j \in Jobs : Ack(j)
    \/ \E j \in Jobs : RetryC(j)
    \/ \E j \in Jobs : GiveUp(j)
    \/ Finished

NextD ==
    \/ \E j \in Jobs : Deliver(j)
    \/ \E j \in Jobs : AckD(j)
    \/ \E j \in Jobs : Retry(j)
    \/ \E j \in Jobs : GiveUp(j)
    \/ Finished

NextE ==
    \/ \E j \in Jobs : Deliver(j)
    \/ \E j \in Jobs : Ack(j)
    \/ \E j \in Jobs : Retry(j)
    \/ \E j \in Jobs : GiveUpE(j)
    \/ Finished

SpecA == Init /\ [][NextA]_vars
SpecB == Init /\ [][NextB]_vars
SpecC == Init /\ [][NextC]_vars
SpecD == Init /\ [][NextD]_vars
SpecE == Init /\ [][NextE]_vars
=============================================================================
