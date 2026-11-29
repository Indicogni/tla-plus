\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE NaiveMutex ------------------------------
(* Mutual exclusion, attempt 1: look, then raise your flag. Each process has
   a flag that says "I am inside". To enter, a process waits until the other
   flag is down, then raises its own: two steps, because a real machine reads
   one word and writes another as two separate operations. A process may
   also leave for good instead of entering again. Abstracted away: what the
   processes do inside and outside, and how long anything takes. *)
EXTENDS Naturals

CONSTANT Procs  \* the two processes; the cfgs use {p1, p2}. The algorithm is
                \* for exactly two, and each one names "the other"

VARIABLES
    flag,  \* flag[p] is TRUE while p says it is inside
    pc     \* pc[p]: "idle", "check", "set", "inside" or "gone"

vars == << flag, pc >>

Other(p) == CHOOSE q \in Procs : q # p

TypeOK ==
    /\ flag \in [Procs -> BOOLEAN]
    /\ pc \in [Procs -> {"idle", "check", "set", "inside", "gone"}]

Init ==
    /\ flag = [p \in Procs |-> FALSE]
    /\ pc = [p \in Procs |-> "idle"]

\* Decide to enter.
Want(p) ==
    /\ pc[p] = "idle"
    /\ pc' = [pc EXCEPT ![p] = "check"]
    /\ UNCHANGED flag

\* Wait until the other flag is down: this step can only happen then.
Check(p) ==
    /\ pc[p] = "check"
    /\ ~flag[Other(p)]
    /\ pc' = [pc EXCEPT ![p] = "set"]
    /\ UNCHANGED flag

\* Raise your own flag and go in.
Set(p) ==
    /\ pc[p] = "set"
    /\ flag' = [flag EXCEPT ![p] = TRUE]
    /\ pc' = [pc EXCEPT ![p] = "inside"]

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
        \/ Check(p)
        \/ Set(p)
        \/ Exit(p)
        \/ Leave(p)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* >>> GAP g1 (warm-up): the requirement: the two processes are never both inside at once.
MutualExclusion == \A p \in Procs : pc[p] = "inside" => pc[Other(p)] # "inside"
\* <<< GAP g1

\* Witness: a process really gets inside.
OneInside == \E p \in Procs : pc[p] = "inside"
=============================================================================
