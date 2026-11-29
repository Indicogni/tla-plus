\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE PetersonByHand ----------------------------
(* Peterson's mutual exclusion for two processes, with the program counter
   written by hand. It keeps attempt 2's flags ("I want in") and adds attempt
   3's turn, used only to break a tie: raise your flag, give the turn away,
   then wait until the other does not want in or the turn has come back to
   you. Every step but Enter reads or writes at most one shared variable;
   Enter reads two in one step (see lesson 06-04). A process may also leave for
   good. Abstracted away: what the processes do inside and outside,
   timing, and the hardware's memory ordering (see the lesson). *)
EXTENDS Naturals

CONSTANT Procs  \* the two processes; the cfgs use {p1, p2}

VARIABLES
    flag,  \* flag[p] is TRUE while p wants in or is inside
    turn,  \* who yields if both want in: the last to write it waits
    pc     \* pc[p]: "idle", "giveway", "wait", "inside" or "gone"

vars == << flag, turn, pc >>

Other(p) == CHOOSE q \in Procs : q # p

TypeOK ==
    /\ flag \in [Procs -> BOOLEAN]
    /\ turn \in Procs
    /\ pc \in [Procs -> {"idle", "giveway", "wait", "inside", "gone"}]

Init ==
    /\ flag = [p \in Procs |-> FALSE]
    /\ turn \in Procs
    /\ pc = [p \in Procs |-> "idle"]

\* Step 1: say you want in.
Want(p) ==
    /\ pc[p] = "idle"
    /\ flag' = [flag EXCEPT ![p] = TRUE]
    /\ pc' = [pc EXCEPT ![p] = "giveway"]
    /\ UNCHANGED turn

\* Step 2: give the turn to the other process.
GiveWay(p) ==
    /\ pc[p] = "giveway"
    /\ turn' = Other(p)
    /\ pc' = [pc EXCEPT ![p] = "wait"]
    /\ UNCHANGED flag

\* Step 3: go in once the other does not want in, or it is your turn.
Enter(p) ==
    /\ pc[p] = "wait"
    /\ \/ ~flag[Other(p)]
       \/ turn = p
    /\ pc' = [pc EXCEPT ![p] = "inside"]
    /\ UNCHANGED << flag, turn >>

\* Come out and lower your flag.
Exit(p) ==
    /\ pc[p] = "inside"
    /\ flag' = [flag EXCEPT ![p] = FALSE]
    /\ pc' = [pc EXCEPT ![p] = "idle"]
    /\ UNCHANGED turn

\* Stop wanting in, for good.
Leave(p) ==
    /\ pc[p] = "idle"
    /\ pc' = [pc EXCEPT ![p] = "gone"]
    /\ UNCHANGED << flag, turn >>

\* Both processes have left; from here on nothing changes (lesson 06-05).
Finished ==
    /\ \A p \in Procs : pc[p] = "gone"
    /\ UNCHANGED vars

Next ==
    \/ \E p \in Procs :
        \/ Want(p)
        \/ GiveWay(p)
        \/ Enter(p)
        \/ Exit(p)
        \/ Leave(p)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The requirement: never both inside at once.
MutualExclusion == \A p \in Procs : pc[p] = "inside" => pc[Other(p)] # "inside"

\* Witness: both processes wait at the door with both flags up, so only turn
\* decides who goes in: the tie-break really runs.
BothWaiting == \A p \in Procs : pc[p] = "wait"

\* Witness: one process is inside while the other waits at the door: the door
\* holds a process back.
Contended == \E p \in Procs : pc[p] = "inside" /\ pc[Other(p)] = "wait"

\* Witness: one process is inside, the other has left for good, and the turn
\* names the one that left. Attempt 3 lets a process in only on its own turn,
\* so it never reaches this state.
AloneInside ==
    \E p \in Procs : pc[p] = "inside" /\ pc[Other(p)] = "gone" /\ turn = Other(p)
=============================================================================
