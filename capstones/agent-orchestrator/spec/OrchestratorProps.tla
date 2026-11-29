\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE OrchestratorProps -------------------------
(* Your properties for the orchestrator capstone: the owner's requirements,
   the refinement mapping onto the task ledger, and the symmetry you argue
   for. When it ships, the capstone grader will check Safety and Liveness on
   your spec, on the reference spec and on every hand mutant, and Ref!Spec
   on your spec. *)
EXTENDS Orchestrator, TLC

\* >>> GAP g1 (capstone): the owner's safety requirements, as one state predicate.
Safety == TRUE                              \* GAP
\* <<< GAP g1

\* >>> GAP g2 (capstone): every task eventually ends, done or cancelled.
Liveness == TRUE                            \* GAP
\* <<< GAP g2

\* >>> GAP g3 (capstone): the refinement mapping onto the task ledger in GateRef.tla.
Ref == INSTANCE GateRef WITH                \* GAP
    ledger <- [t \in Tasks |-> "open"],
    deploys <- [t \in Tasks |-> 0]
\* <<< GAP g3

\* Supplied: the refinement as a property a cfg can name.
Refinement == Ref!Spec

\* >>> GAP g4 (capstone): the permutations your symmetry cfg uses, if you argue a symmetry.
WorkerSymmetry == {}                        \* GAP
\* <<< GAP g4
=============================================================================
