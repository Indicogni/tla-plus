\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE LockServiceProps --------------------------
(* Your property for the lock service gate: an inductive invariant. The
   grader checks it from every typed state that satisfies it, one step at a
   time, on your spec, on the reference spec and on every mutant. *)
EXTENDS LockService, FiniteSets

\* >>> GAP g1 (gate): an inductive invariant that implies OneHolder. It may mention pc, server and net; leave events out.
Safety == TRUE                               \* GAP
\* <<< GAP g1

\* ---- Supplied for the grader. Do not edit below this line. ----
\* Step 6 of the grader runs your Safety against these. Step 3 uses the
\* grader's own copies, and fails if these no longer say the same thing.

\* Every state with the right types, no events yet, and Safety true. The
\* counter starts at 0 because nothing in the protocol reads it.
GradeInit ==
    /\ pc \in [Nodes -> {"idle", "waiting", "holding"}]
    /\ server \in Nodes \cup {Free}
    /\ net \in SUBSET Messages
    /\ events = 0
    /\ Safety

GradeSpec == GradeInit /\ [][Next]_vars

\* TLC explores the states with at most one event and checks the invariants
\* in their successors too: one or two steps from each starting state.
GradeBound == events <= 1
=============================================================================
