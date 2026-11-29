\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE TurnMutex ------------------------------
(* Mutual exclusion, attempt 3: take turns. One shared variable says whose
   turn it is. A process enters only on its own turn and hands the turn over
   on the way out. A process may also leave for good instead of entering
   again. Abstracted away: what the processes do inside and outside, and how
   long anything takes. *)
EXTENDS Naturals

CONSTANT Procs  \* the two processes; the cfgs use {p1, p2}

VARIABLES
    turn,  \* the process allowed in next
    pc     \* pc[p]: "idle", "wait", "inside" or "gone"

vars == << turn, pc >>

Other(p) == CHOOSE q \in Procs : q # p

TypeOK ==
    /\ turn \in Procs
    /\ pc \in [Procs -> {"idle", "wait", "inside", "gone"}]

\* Either process may hold the first turn.
Init ==
    /\ turn \in Procs
    /\ pc = [p \in Procs |-> "idle"]

\* Decide to enter.
Want(p) ==
    /\ pc[p] = "idle"
    /\ pc' = [pc EXCEPT ![p] = "wait"]
    /\ UNCHANGED turn

\* Wait for your turn, then go in.
Enter(p) ==
    /\ pc[p] = "wait"
    /\ turn = p
    /\ pc' = [pc EXCEPT ![p] = "inside"]
    /\ UNCHANGED turn

\* Come out and hand the turn to the other process.
Exit(p) ==
    /\ pc[p] = "inside"
    /\ turn' = Other(p)
    /\ pc' = [pc EXCEPT ![p] = "idle"]

\* Stop wanting in, for good.
Leave(p) ==
    /\ pc[p] = "idle"
    /\ pc' = [pc EXCEPT ![p] = "gone"]
    /\ UNCHANGED turn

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
