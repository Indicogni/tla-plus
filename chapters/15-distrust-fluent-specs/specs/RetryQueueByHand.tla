\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE RetryQueueByHand ---------------------------
(* The bounded retry queue as a teammate wrote it by hand, for 15-01. One
   status per job instead of four sets, and a comment trail. It has one bug,
   in RetryJob. Course-written in the style of a first draft. *)
EXTENDS Naturals

CONSTANTS
    Jobs,           \* the cfg uses {j1, j2}
    MaxAttempts     \* the cfg uses 2

VARIABLES
    status,         \* status[j] is "queued", "running", "ok" or "failed"
    tries           \* tries[j]: attempts so far

vars == << status, tries >>

TypeOK ==
    /\ status \in [Jobs -> {"queued", "running", "ok", "failed"}]
    /\ tries \in [Jobs -> Nat]

Init ==
    /\ status = [j \in Jobs |-> "queued"]
    /\ tries = [j \in Jobs |-> 0]

\* worker picks up a queued job
StartJob(j) ==
    /\ status[j] = "queued"
    /\ status' = [status EXCEPT ![j] = "running"]
    /\ tries' = [tries EXCEPT ![j] = @ + 1]

\* job worked
FinishJob(j) ==
    /\ status[j] = "running"
    /\ status' = [status EXCEPT ![j] = "ok"]
    /\ UNCHANGED tries

\* job failed, put it back if we still can (TODO: backoff?)
RetryJob(j) ==
    /\ status[j] = "running"
    /\ tries[j] <= MaxAttempts
    /\ status' = [status EXCEPT ![j] = "queued"]
    /\ UNCHANGED tries

\* job failed and we are out of tries
FailJob(j) ==
    /\ status[j] = "running"
    /\ tries[j] = MaxAttempts
    /\ status' = [status EXCEPT ![j] = "failed"]
    /\ UNCHANGED tries

\* nothing left to do (so TLC does not call the end a deadlock)
AllDone ==
    /\ \A j \in Jobs : status[j] \in {"ok", "failed"}
    /\ UNCHANGED vars

Next ==
    \/ \E j \in Jobs : StartJob(j)
    \/ \E j \in Jobs : FinishJob(j)
    \/ \E j \in Jobs : RetryJob(j)
    \/ \E j \in Jobs : FailJob(j)
    \/ AllDone

Spec == Init /\ [][Next]_vars

\* the requirement: never more tries than allowed
AttemptsBounded == \A j \in Jobs : tries[j] <= MaxAttempts
=============================================================================
