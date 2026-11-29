\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ShardedKVProps ----------------------------
(* Your properties for the sharded store: the owner's requirements, the
   refinement mapping onto the atomic store in GateRef.tla, and the symmetry
   you argue for. The grader (./tla check --capstone sharded-kv, BRIEF.md)
   checks Safety and Liveness on your spec, on the reference spec and on
   every mutant, and Ref!Spec and Ref!Liveness on your spec. The cfgs next
   to this file check them on your spec and on three proposals. *)
EXTENDS ShardedKV, TLC

\* >>> GAP g1 (capstone): the owner's safety requirement, as one state predicate over the variables.
Safety == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (capstone): the owner's liveness requirement: every request is answered, and a key nobody serves is served again.
Liveness == TRUE                             \* GAP
\* <<< GAP g2

\* >>> GAP g3 (capstone): the refinement mapping: the atomic store's value for each key, read off your variables. pending and reply keep their names.
Ref == INSTANCE GateRef WITH store <- [k \in Keys |-> 0]     \* GAP
\* <<< GAP g3

\* Supplied: the refinement as properties a cfg can name. (Not RefSpec: the
\* grader defines that name itself when it checks your mapping.)
FollowsAtomicKV == Ref!Spec
AtomicLiveness == Ref!Liveness

\* >>> GAP g4 (capstone): the permutations your symmetry cfg uses. Argue in DECISIONS.md why they are sound.
Symmetry == {}                               \* GAP
\* <<< GAP g4
=============================================================================
