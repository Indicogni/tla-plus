\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE MCRelay -------------------------------
(* The symmetry set for Relay. The spec treats the runners alike, so this
   set is sound for invariants. It is not sound for liveness: see 12-03. *)
EXTENDS Relay

RunnerSymmetry == Permutations(Runners)
=============================================================================
