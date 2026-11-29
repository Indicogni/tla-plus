\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE PoliteLock ------------------------------
(* A lock shared by a foreground process A and a background job B. To keep
   the foreground snappy, B is polite: it takes the lock only while A is idle.
   It abstracts away what either does with the lock and how long it takes. *)
EXTENDS Naturals

CONSTANTS
    A,  \* the foreground process; the cfg makes it a model value
    B   \* the background job

Procs == {A, B}

VARIABLES
    pc,     \* pc[p] is "idle", "waiting" or "cs"
    lock    \* TRUE while someone holds the lock

vars == << pc, lock >>

TypeOK ==
    /\ pc \in [Procs -> {"idle", "waiting", "cs"}]
    /\ lock \in BOOLEAN

Init ==
    /\ pc = [p \in Procs |-> "idle"]
    /\ lock = FALSE

Request(p) ==
    /\ pc[p] = "idle"
    /\ pc' = [pc EXCEPT ![p] = "waiting"]
    /\ UNCHANGED lock

\* B's politeness is the second disjunct: it takes the lock only while A is idle.
Acquire(p) ==
    /\ pc[p] = "waiting"
    /\ lock = FALSE
    /\ \/ p = A
       \/ pc[A] = "idle"
    /\ pc' = [pc EXCEPT ![p] = "cs"]
    /\ lock' = TRUE

Release(p) ==
    /\ pc[p] = "cs"
    /\ pc' = [pc EXCEPT ![p] = "idle"]
    /\ lock' = FALSE

Next ==
    \/ \E p \in Procs : Request(p)
    \/ \E p \in Procs : Acquire(p)
    \/ \E p \in Procs : Release(p)

Spec == Init /\ [][Next]_vars

\* The teammate's fairness: strong fairness on everything. NoStarvation passes.
SFSpec ==
    /\ Spec
    /\ \A p \in Procs : SF_vars(Request(p))
    /\ \A p \in Procs : SF_vars(Acquire(p))
    /\ \A p \in Procs : SF_vars(Release(p))

\* >>> GAP g1 (core): the fairness the real system is designed to have: a preemptive scheduler runs a thread that stays able to run, and nobody has to ask for the lock.
HonestSpec ==
    /\ Spec
    /\ \A p \in Procs : WF_vars(Acquire(p))
    /\ \A p \in Procs : WF_vars(Release(p))
\* <<< GAP g1

Mutex == \A p, q \in Procs : (pc[p] = "cs" /\ pc[q] = "cs") => p = q

NoStarvation == \A p \in Procs : (pc[p] = "waiting") ~> (pc[p] = "cs")

Progress == (\E p \in Procs : pc[p] = "waiting") ~> lock

\* Witness: A holds the lock while B waits for it.
BWaits == pc[A] = "cs" /\ pc[B] = "waiting"
=============================================================================
