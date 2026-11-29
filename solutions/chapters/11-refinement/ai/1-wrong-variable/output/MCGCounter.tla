\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCGCounter ------------------------------
(* Refinement check: GCounter implements AtomicCounter.

   Mapping, repaired by the course: the abstract count is every increment
   that has happened anywhere, which is the sum of each replica's own entry,
   view[r][r]. No replica's view is that number until the replicas have
   merged, and a merge can make a view jump by more than one. *)
EXTENDS GCounter

Own == [r \in Replicas |-> view[r][r]]

C == INSTANCE AtomicCounter WITH count <- SumOver(Own, Replicas)

CountInit == C!Init
CountStep == [][C!Next]_C!vars

\* Witness: the abstract counter reaches every increment of the model.
CountMoved == C!AtLeast(Max * 2)
=============================================================================
