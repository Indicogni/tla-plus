\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE GuardedBackup ---------------------------
(* Course-written evidence for REVIEW-ANSWER.md: the teammate's Backup with
   only one change, a guard on Finished. Nothing else is fixed, so the lock
   order still allows the jobs to get stuck, and now TLC says so.

   The nightly backup. Two jobs run at the same time: "db" dumps the
   database and "files" archives the shared drive. Each job needs both the
   disk (to write to) and the network (to upload over), takes them one at a
   time, does its work, and gives both back. Abstracts away sizes, speeds and
   retries: one step takes a resource, one step does the whole backup. *)
EXTENDS Naturals

Jobs == {"db", "files"}

\* The order in which each job takes the two resources.
FirstOf(j) == IF j = "db" THEN "disk" ELSE "net"
SecondOf(j) == IF j = "db" THEN "net" ELSE "disk"

VARIABLES
    owner,  \* owner[r] is the job holding resource r, or "none"
    pc      \* pc[j] is "start", "half", "ready" or "done"

vars == << owner, pc >>

TypeOK ==
    /\ owner \in [{"disk", "net"} -> Jobs \cup {"none"}]
    /\ pc \in [Jobs -> {"start", "half", "ready", "done"}]

Init ==
    /\ owner = [r \in {"disk", "net"} |-> "none"]
    /\ pc = [j \in Jobs |-> "start"]

TakeFirst(j) ==
    /\ pc[j] = "start"
    /\ owner[FirstOf(j)] = "none"
    /\ owner' = [owner EXCEPT ![FirstOf(j)] = j]
    /\ pc' = [pc EXCEPT ![j] = "half"]

TakeSecond(j) ==
    /\ pc[j] = "half"
    /\ owner[SecondOf(j)] = "none"
    /\ owner' = [owner EXCEPT ![SecondOf(j)] = j]
    /\ pc' = [pc EXCEPT ![j] = "ready"]

\* Do the backup and give both resources back.
RunAndRelease(j) ==
    /\ pc[j] = "ready"
    /\ owner' = [r \in {"disk", "net"} |-> "none"]
    /\ pc' = [pc EXCEPT ![j] = "done"]

\* The one change: Finished is allowed only once both jobs are done.
Finished ==
    /\ \A j \in Jobs : pc[j] = "done"
    /\ UNCHANGED vars

Next ==
    \/ \E j \in Jobs : TakeFirst(j)
    \/ \E j \in Jobs : TakeSecond(j)
    \/ \E j \in Jobs : RunAndRelease(j)
    \/ Finished

Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

\* No resource is held by a job that is not using it.
HeldOnlyWhileWorking ==
    \A r \in {"disk", "net"} : owner[r] # "none" => pc[owner[r]] \in {"half", "ready"}

\* Both jobs finish.
BothDone == \A j \in Jobs : pc[j] = "done"
EventuallyBothDone == <>BothDone

\* Witness: one backup is complete.
OneBackupDone == \E j \in Jobs : pc[j] = "done"
=============================================================================
