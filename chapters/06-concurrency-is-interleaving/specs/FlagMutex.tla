\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE FlagMutex ------------------------------
(* Mutual exclusion, attempt 2: raise your flag first, then wait. The flag now
   means "I want in". A process raises it, then waits until the other flag is
   down before entering. A process may also leave for good instead of
   entering again. Abstracted away: what the processes do inside and
   outside, and how long anything takes. *)
EXTENDS Naturals

CONSTANT Procs  \* the two processes; the cfgs use {p1, p2}

VARIABLES
    flag,  \* flag[p] is TRUE while p wants in or is inside
    pc     \* pc[p]: "idle", "wait", "inside" or "gone"

vars == << flag, pc >>

Other(p) == CHOOSE q \in Procs : q # p

TypeOK ==
    /\ flag \in [Procs -> BOOLEAN]
    /\ pc \in [Procs -> {"idle", "wait", "inside", "gone"}]

Init ==
    /\ flag = [p \in Procs |-> FALSE]
    /\ pc = [p \in Procs |-> "idle"]

\* Decide to enter, and say so at once.
Want(p) ==
    /\ pc[p] = "idle"
    /\ flag' = [flag EXCEPT ![p] = TRUE]
    /\ pc' = [pc EXCEPT ![p] = "wait"]

\* Wait until the other flag is down, then go in.
Enter(p) ==
    /\ pc[p] = "wait"
    /\ ~flag[Other(p)]
    /\ pc' = [pc EXCEPT ![p] = "inside"]
    /\ UNCHANGED flag

\* Come out and lower your flag.
Exit(p) ==
    /\ pc[p] = "inside"
    /\ flag' = [flag EXCEPT ![p] = FALSE]
    /\ pc' = [pc EXCEPT ![p] = "idle"]

\* Stop wanting in, for good.
Leave(p) ==
    /\ pc[p] = "idle"
    /\ pc' = [pc EXCEPT ![p] = "gone"]
    /\ UNCHANGED flag

\* Both processes have left; from here on nothing changes (lesson 06-05).
Finished ==
    /\ \A p \in Procs : pc[p] = "gone"
    /\ UNCHANGED vars

Next ==
    \/ \E p \in Procs :
        \/ Want(p)
        \/ Enter(p)
        \/ Exit(p)
        \/ Leave(p)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The requirement: never both inside at once.
MutualExclusion == \A p \in Procs : pc[p] = "inside" => pc[Other(p)] # "inside"

\* Witness: a process really gets inside.
OneInside == \E p \in Procs : pc[p] = "inside"
=============================================================================
