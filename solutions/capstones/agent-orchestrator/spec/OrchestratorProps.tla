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
\* Requirement 1: no task is deployed twice.
OnceOnly == \A t \in Tasks : effects[t] <= 1

\* Requirement 2: no deploy without a human's approval. Checked in the state
\* right after the deploy, so "before" needs no history.
ApprovedFirst == \A t \in Tasks : effects[t] > 0 => t \in approved

\* Requirement 3: the run never makes more calls than its budget.
WithinBudget == spent <= Budget

\* Requirement 4: a task reported done was deployed, and a cancelled task
\* never is, not even by a request that lands after the cancel.
DoneDeployed == \A t \in Tasks : status[t] = "done" => effects[t] = 1
CancelledClean == \A t \in Tasks : status[t] = "cancelled" => effects[t] = 0

Safety == OnceOnly /\ ApprovedFirst /\ WithinBudget /\ DoneDeployed /\ CancelledClean

\* Not an owner's requirement, but a sentence of BRIEF.md that the fairness on
\* Cancel relies on: the planner cancels only for one of its two reasons. A
\* step property, so it is not part of Safety.
CancelReason ==
    [][\A t \in Tasks : status[t] # "cancelled" /\ status'[t] = "cancelled"
                          => t \notin approved \/ spent >= Budget]_vars
\* <<< GAP g1

\* >>> GAP g2 (capstone): every task eventually ends, done or cancelled.
Liveness ==
    \A t \in Tasks : <>(status[t] \in {"done", "cancelled"})
\* <<< GAP g2

\* >>> GAP g3 (capstone): the refinement mapping onto the task ledger in GateRef.tla.
\* A finished task is what its status says. An unfinished one is "approved"
\* once a human approved it, and "open" before. The ledger's deploys are the
\* deploys that really happened.
Ref == INSTANCE GateRef WITH
    ledger <- [t \in Tasks |->
                 IF status[t] \in {"done", "cancelled"} THEN status[t]
                 ELSE IF t \in approved THEN "approved"
                 ELSE "open"],
    deploys <- effects
\* <<< GAP g3

\* Supplied: the refinement as a property a cfg can name.
Refinement == Ref!Spec

\* >>> GAP g4 (capstone): the permutations your symmetry cfg uses, if you argue a symmetry.
\* Nothing in Orchestrator tells one worker from another: no worker is
\* named, compared or ordered, and every action quantifies over all of them.
\* Swapping w1 and w2 in any behavior gives a behavior of the spec.
WorkerSymmetry == Permutations(Workers)
\* <<< GAP g4
=============================================================================
