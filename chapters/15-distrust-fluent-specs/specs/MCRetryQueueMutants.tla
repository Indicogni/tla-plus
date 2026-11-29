\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCRetryQueueMutants --------------------------
(* Two hand mutants of the reference RetryQueue, for 15-03: the course's
   own measurement of its own invariants. Each mutant changes one action.
   The cfgs check the four invariants from RetryQueue.cfg on each mutant. *)
EXTENDS RetryQueue

\* Mutant d: a job can be acknowledged while it is still waiting.
AckWaiting(j) ==
    /\ j \in pending \cup inflight
    /\ inflight' = inflight \ {j}
    /\ done' = done \cup {j}
    /\ UNCHANGED << pending, dead, attempts >>

\* Mutant e: any job on its last attempt can be dead-lettered, even one
\* that is no longer in flight.
GiveUpAnywhere(j) ==
    /\ attempts[j] = MaxAttempts
    /\ inflight' = inflight \ {j}
    /\ dead' = dead \cup {j}
    /\ UNCHANGED << pending, done, attempts >>

NextD ==
    \/ \E j \in Jobs : Deliver(j)
    \/ \E j \in Jobs : AckWaiting(j)
    \/ \E j \in Jobs : Retry(j)
    \/ \E j \in Jobs : GiveUp(j)
    \/ Finished

NextE ==
    \/ \E j \in Jobs : Deliver(j)
    \/ \E j \in Jobs : Ack(j)
    \/ \E j \in Jobs : Retry(j)
    \/ \E j \in Jobs : GiveUpAnywhere(j)
    \/ Finished

SpecD == Init /\ [][NextD]_vars
SpecE == Init /\ [][NextE]_vars

\* A job is never both acknowledged and dead-lettered. Mutant e breaks it.
SettledOnce == done \cap dead = {}
=============================================================================
