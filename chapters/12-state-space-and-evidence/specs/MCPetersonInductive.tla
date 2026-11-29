\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE MCPetersonInductive -------------------------
(* Checks of PetersonInductive that start somewhere other than Init. Each
   initial predicate below is a set of states, most of them unreachable.
   The breadth-first cfgs take one step from each, and an invariant
   violation at the second state means the candidate is not inductive.
   The simulation cfg walks up to its depth from a random sample, so its
   trace can be longer. *)
EXTENDS PetersonInductive, Randomization

\* Every state with the right types in which MutualExclusion holds.
WeakInit == TypeOK /\ MutualExclusion

\* Every state with the right types in which the strengthened Inv holds.
StrongInit == TypeOK /\ Inv

\* For simulation: the same kind of starting states as WeakInit, drawn at
\* random. RandomSubset picks a few values of pc and of flag without
\* listing every function first; the starting states are the combinations
\* of those in which MutualExclusion holds.
SampledWeakInit ==
    /\ pc \in RandomSubset(12, [Procs -> {"idle", "flagged", "waiting", "critical"}])
    /\ flag \in RandomSubset(3, [Procs -> BOOLEAN])
    /\ turn \in Procs
    /\ MutualExclusion

\* For the state-space lab's induct mode: each state, marked by TLC when it
\* breaks MutualExclusion.
LabView == [pc |-> pc, flag |-> flag, turn |-> turn,
            lab_bad_MutualExclusion |-> ~MutualExclusion]
=============================================================================
