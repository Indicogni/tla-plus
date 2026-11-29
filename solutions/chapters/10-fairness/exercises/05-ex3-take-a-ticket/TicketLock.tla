\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE TicketLock ------------------------------
(* A ticket lock, like the numbered tickets at a deli counter. A process that
   wants the lock takes the next ticket number; the lock serves one number at
   a time, in order. Numbers wrap round modulo Size. It abstracts away the
   hardware's atomic increment and what the critical section does. *)
EXTENDS Naturals

CONSTANTS
    A, B,   \* two processes; the cfg makes them model values
    Size    \* ticket numbers are 0..Size-1, wrapping round; the cfg uses 3,
            \* one more than the processes that can hold a ticket at once

Procs == {A, B}

VARIABLES
    pc,         \* pc[p] is "idle", "waiting" or "cs"
    ticket,     \* ticket[p]: the number p holds while it waits or uses the lock
    nextTicket, \* the number the dispenser hands out next
    serving     \* the number the lock is serving now

vars == << pc, ticket, nextTicket, serving >>

\* >>> GAP g1 (stretch): the type of every variable.
TypeOK ==
    /\ pc \in [Procs -> {"idle", "waiting", "cs"}]
    /\ ticket \in [Procs -> 0..(Size - 1)]
    /\ nextTicket \in 0..(Size - 1)
    /\ serving \in 0..(Size - 1)
\* <<< GAP g1

\* >>> GAP g2 (stretch): everyone idle, every ticket 0, the dispenser and the lock both at 0.
Init ==
    /\ pc = [p \in Procs |-> "idle"]
    /\ ticket = [p \in Procs |-> 0]
    /\ nextTicket = 0
    /\ serving = 0
\* <<< GAP g2

\* >>> GAP g3 (stretch): an idle process takes the next number, and the dispenser moves on.
TakeTicket(p) ==
    /\ pc[p] = "idle"
    /\ pc' = [pc EXCEPT ![p] = "waiting"]
    /\ ticket' = [ticket EXCEPT ![p] = nextTicket]
    /\ nextTicket' = (nextTicket + 1) % Size
    /\ UNCHANGED serving
\* <<< GAP g3

\* >>> GAP g4 (stretch): a waiting process enters when its number is being served.
Enter(p) ==
    /\ pc[p] = "waiting"
    /\ ticket[p] = serving
    /\ pc' = [pc EXCEPT ![p] = "cs"]
    /\ UNCHANGED << ticket, nextTicket, serving >>
\* <<< GAP g4

\* >>> GAP g5 (stretch): the process in the critical section leaves, and the lock serves the next number.
Leave(p) ==
    /\ pc[p] = "cs"
    /\ pc' = [pc EXCEPT ![p] = "idle"]
    /\ serving' = (serving + 1) % Size
    /\ UNCHANGED << ticket, nextTicket >>
\* <<< GAP g5

Next ==
    \/ \E p \in Procs : TakeTicket(p)
    \/ \E p \in Procs : Enter(p)
    \/ \E p \in Procs : Leave(p)

Spec == Init /\ [][Next]_vars

\* >>> GAP g6 (stretch): the fairness that makes NoStarvation hold. Weak fairness only, and nobody has to want the lock.
LiveSpec ==
    /\ Spec
    /\ \A p \in Procs : WF_vars(Enter(p))
    /\ \A p \in Procs : WF_vars(Leave(p))
\* <<< GAP g6

\* >>> GAP g7 (stretch): Mutex (never two processes in the critical section) and NoStarvation (every waiting process eventually enters).
Mutex == \A p, q \in Procs : (pc[p] = "cs" /\ pc[q] = "cs") => p = q
NoStarvation == \A p \in Procs : (pc[p] = "waiting") ~> (pc[p] = "cs")
\* <<< GAP g7

\* Witness, supplied: one process uses the lock while the other waits.
OneWaits == \E p, q \in Procs : pc[p] = "cs" /\ pc[q] = "waiting"
=============================================================================
