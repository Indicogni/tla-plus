\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE PrimaryHandoffProps -------------------------
(* Your property for the primary handoff twin: an inductive invariant. The
   grader checks it from every typed state that satisfies it, one step at a
   time, on your spec, on the reference spec and on every mutant. *)
EXTENDS PrimaryHandoff, FiniteSets

\* >>> GAP g1 (twin): an inductive invariant that implies OnePrimary. It may mention role, directory and net; leave changes out.
\* The primary role is a token. It sits with a primary or in a handoff on
\* its way, the directory points at wherever it is, and at most one copy
\* of it exists.
Safety ==
    /\ \A r \in Replicas : role[r] = "primary" => directory = r
    /\ \A r \in Replicas : HandoffMsg(r) \in net => directory = r
    /\ \A r \in Replicas : ~(role[r] = "primary" /\ HandoffMsg(r) \in net)
\* <<< GAP g1

\* ---- Supplied for the grader. Do not edit below this line. ----
\* Step 6 of the grader runs your Safety against these. Step 3 uses the
\* grader's own copies, and fails if these no longer say the same thing.

\* Every state with the right types, no changes yet, and Safety true. The
\* counter starts at 0 because nothing in the protocol reads it.
GradeInit ==
    /\ role \in [Replicas -> {"backup", "candidate", "primary"}]
    /\ directory \in Replicas
    /\ net \in SUBSET Messages
    /\ changes = 0
    /\ Safety

GradeSpec == GradeInit /\ [][Next]_vars

\* TLC explores the states with at most one change and checks the invariants
\* in their successors too: one or two steps from each starting state.
GradeBound == changes <= 1
=============================================================================
