\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE FairLock -------------------------------
(* Two processes share one lock. A process asks for the lock, takes it when it
   is free, uses it, and gives it back. It abstracts away what the critical
   section does and how long anything takes. The module defines one behavior
   spec per fairness assumption, so that a cfg picks the assumption to check. *)
EXTENDS Naturals

CONSTANTS
    A,  \* a process; the cfg makes it a model value
    B   \* the other process; two are enough for one to starve the other

Procs == {A, B}

VARIABLES
    pc,     \* pc[p] is "idle", "waiting" or "cs" (in the critical section)
    lock    \* TRUE while some process holds the lock

vars == << pc, lock >>

TypeOK ==
    /\ pc \in [Procs -> {"idle", "waiting", "cs"}]
    /\ lock \in BOOLEAN

Init ==
    /\ pc = [p \in Procs |-> "idle"]
    /\ lock = FALSE

\* A process decides it wants the lock. Nothing forces this: a process may
\* stay idle forever, and that is not a bug.
Request(p) ==
    /\ pc[p] = "idle"
    /\ pc' = [pc EXCEPT ![p] = "waiting"]
    /\ UNCHANGED lock

\* A waiting process takes the lock, but only while it is free.
Acquire(p) ==
    /\ pc[p] = "waiting"
    /\ lock = FALSE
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

\* No fairness at all: the scheduler may stop whenever it likes.
Spec == Init /\ [][Next]_vars

\* The system as a whole never stops while some step is possible.
WFNextSpec == Spec /\ WF_vars(Next)

\* Each process's Acquire and Release are weakly fair: a step that stays
\* possible forever eventually happens.
WFSpec ==
    /\ Spec
    /\ \A p \in Procs : WF_vars(Acquire(p))
    /\ \A p \in Procs : WF_vars(Release(p))

\* Acquire becomes strongly fair: a step that keeps becoming possible
\* eventually happens. Release stays weakly fair.
SFSpec ==
    /\ Spec
    /\ \A p \in Procs : SF_vars(Acquire(p))
    /\ \A p \in Procs : WF_vars(Release(p))

\* Safety: never two processes in the critical section.
Mutex == \A p, q \in Procs : (pc[p] = "cs" /\ pc[q] = "cs") => p = q

\* ~> is read "leads to".
\* >>> GAP g1 (warm-up): every process that waits eventually gets the lock.
NoStarvation == \A p \in Procs : (pc[p] = "waiting") ~> (pc[p] = "cs")
\* <<< GAP g1

\* Liveness, weaker: if anyone waits, someone eventually holds the lock.
Progress == (\E p \in Procs : pc[p] = "waiting") ~> lock

\* Witness: one process holds the lock while the other waits for it. Reaching
\* it needs two requests and an acquire.
Contended == \E p, q \in Procs : pc[p] = "cs" /\ pc[q] = "waiting"
=============================================================================
