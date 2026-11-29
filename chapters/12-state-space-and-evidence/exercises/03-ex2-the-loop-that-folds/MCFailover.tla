\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCFailover ------------------------------
(* The model-checking wrapper for Failover: its symmetry set. No constant,
   action or property names a particular replica, so the set is sound for
   invariants. Whether it is sound for liveness is the exercise. *)
EXTENDS Failover

ReplicaSymmetry == Permutations(Replicas)
=============================================================================
