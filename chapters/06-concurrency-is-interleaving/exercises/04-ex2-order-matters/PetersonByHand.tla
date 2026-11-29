\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE PetersonByHand ----------------------------
(* A teammate's Peterson. To enter, a process makes two writes, here called
   Announce and Settle, then waits. The teammate gives the turn away first
   and raises the flag second: "the turn is the polite part, so it goes
   first; the order of two writes can't matter". A process may also leave
   for good. Abstracted away: what the processes do inside and outside,
   timing, and the hardware's memory ordering. *)
EXTENDS Naturals

CONSTANT Procs  \* the two processes; the cfgs use {p1, p2}

VARIABLES
    flag,  \* flag[p] is TRUE while p wants in or is inside
    turn,  \* who yields if both want in: the last to write it waits
    pc     \* pc[p]: "idle", "settle", "wait", "inside" or "gone"

vars == << flag, turn, pc >>

Other(p) == CHOOSE q \in Procs : q # p

TypeOK ==
    /\ flag \in [Procs -> BOOLEAN]
    /\ turn \in Procs
    /\ pc \in [Procs -> {"idle", "settle", "wait", "inside", "gone"}]

Init ==
    /\ flag = [p \in Procs |-> FALSE]
    /\ turn \in Procs
    /\ pc = [p \in Procs |-> "idle"]

\* The two writes on the way in. Announce is the first, Settle the second.
\* >>> GAP g1 (core): put the two writes in the order that keeps MutualExclusion. Change only what each step writes.
Announce(p) ==
    /\ pc[p] = "idle"
    /\ turn' = Other(p)                      \* GAP
    /\ UNCHANGED flag                        \* GAP
    /\ pc' = [pc EXCEPT ![p] = "settle"]

Settle(p) ==
    /\ pc[p] = "settle"
    /\ flag' = [flag EXCEPT ![p] = TRUE]     \* GAP
    /\ UNCHANGED turn                        \* GAP
    /\ pc' = [pc EXCEPT ![p] = "wait"]
\* <<< GAP g1

\* Go in once the other does not want in, or it is your turn.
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
        \/ Announce(p)
        \/ Settle(p)
        \/ Enter(p)
        \/ Exit(p)
        \/ Leave(p)
    \/ Finished

Spec == Init /\ [][Next]_vars

\* The requirement: never both inside at once.
MutualExclusion == \A p \in Procs : pc[p] = "inside" => pc[Other(p)] # "inside"

\* No step writes both shared variables: the machine writes one word per
\* step, so each of the two writes on the way in is a step of its own.
OneWriteEach == [][~(flag' # flag /\ turn' # turn)]_vars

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
