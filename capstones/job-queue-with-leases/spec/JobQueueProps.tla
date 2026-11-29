\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE JobQueueProps ----------------------------
(* Your properties for the job queue, and your refinement mapping onto the
   course's abstract spec, GateRef. The grader checks Safety and Liveness on
   your spec, on the reference spec and on every mutant, and checks Ref!Spec
   and Ref!Liveness on your spec. Your own cfgs check AckRule. *)
EXTENDS JobQueue, TLC

\* >>> GAP g1 (capstone): the owner's safety requirements, as one state predicate.
Safety == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (capstone): requirement 5, about steps: which step may mark a job done, and what an old receipt changes.
AckRule == [][TRUE]_vars                     \* GAP
\* <<< GAP g2

\* >>> GAP g3 (capstone): no job waits forever.
Liveness == TRUE                             \* GAP
\* <<< GAP g3

\* >>> GAP g4 (capstone): your spec, seen through the abstract spec's eyes.
Ref == INSTANCE GateRef WITH outcome <- [j \in Jobs |-> "pending"], runs <- [j \in Jobs |-> 0]   \* GAP
\* <<< GAP g4

\* For your own runs: JobQueueProps.cfg and JobQueueProps.live.cfg check these.
AbstractSpec == Ref!Spec
AbstractLiveness == Ref!Liveness

\* For JobQueueProps.symmetry.cfg. Your argument goes in DECISIONS.md.
WorkerSymmetry == Permutations(Workers)
=============================================================================
