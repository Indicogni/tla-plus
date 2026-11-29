\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Peterson -------------------------------
(* Two processes guard a critical section with two flags and a turn variable,
   written with hand-made program counters. Each step writes at most one
   shared variable; Enter reads flag and turn together in one step, where the
   textbook wait loop reads them one at a time. It abstracts away the
   hardware's memory model: every write is seen at once by both processes. *)
EXTENDS Naturals

CONSTANTS
    A, B    \* two processes; the cfg makes them model values

Procs == {A, B}
Other(p) == IF p = A THEN B ELSE A

VARIABLES
    pc,     \* pc[p] is "idle", "turn", "wait" or "cs"
    flag,   \* flag[p] is TRUE while p wants the critical section
    turn    \* the process that goes first when both want in

vars == << pc, flag, turn >>

TypeOK ==
    /\ pc \in [Procs -> {"idle", "turn", "wait", "cs"}]
    /\ flag \in [Procs -> BOOLEAN]
    /\ turn \in Procs

Init ==
    /\ pc = [p \in Procs |-> "idle"]
    /\ flag = [p \in Procs |-> FALSE]
    /\ turn = A

\* A process announces that it wants in. Nobody has to want in.
SetFlag(p) ==
    /\ pc[p] = "idle"
    /\ flag' = [flag EXCEPT ![p] = TRUE]
    /\ pc' = [pc EXCEPT ![p] = "turn"]
    /\ UNCHANGED turn

\* >>> GAP g1 (mixed): the second step of the entry protocol: the one write that settles who goes first when both want in.
SetTurn(p) ==
    /\ pc[p] = "turn"
    /\ turn' = p                             \* GAP
    /\ pc' = [pc EXCEPT ![p] = "wait"]
    /\ UNCHANGED flag
\* <<< GAP g1

\* Enter when the other process does not want in, or it is our turn.
Enter(p) ==
    /\ pc[p] = "wait"
    /\ \/ flag[Other(p)] = FALSE
       \/ turn = p
    /\ pc' = [pc EXCEPT ![p] = "cs"]
    /\ UNCHANGED << flag, turn >>

Exit(p) ==
    /\ pc[p] = "cs"
    /\ flag' = [flag EXCEPT ![p] = FALSE]
    /\ pc' = [pc EXCEPT ![p] = "idle"]
    /\ UNCHANGED turn

Next ==
    \/ \E p \in Procs : SetFlag(p)
    \/ \E p \in Procs : SetTurn(p)
    \/ \E p \in Procs : Enter(p)
    \/ \E p \in Procs : Exit(p)

Spec == Init /\ [][Next]_vars

\* Weak fairness on every step after the first: a process that has started
\* the protocol keeps going whenever it can.
LiveSpec ==
    /\ Spec
    /\ \A p \in Procs : WF_vars(SetTurn(p))
    /\ \A p \in Procs : WF_vars(Enter(p))
    /\ \A p \in Procs : WF_vars(Exit(p))

Mutex == \A p, q \in Procs : (pc[p] = "cs" /\ pc[q] = "cs") => p = q

\* Every process that has raised its flag eventually enters.
NoStarvation == \A p \in Procs : (flag[p] /\ pc[p] # "cs") ~> (pc[p] = "cs")

\* Witness: one process is inside while the other waits at the door.
OneWaits == \E p \in Procs : pc[p] = "cs" /\ pc[Other(p)] = "wait"
=============================================================================
