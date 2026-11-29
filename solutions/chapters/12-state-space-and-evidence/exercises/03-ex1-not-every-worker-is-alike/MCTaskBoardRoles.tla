\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCTaskBoardRoles ---------------------------
(* The model-checking wrapper for TaskBoardRoles: its symmetry set. A
   symmetry set is a claim about the spec: swapping the elements it
   permutes turns every reachable state into one that is just as reachable
   and just as good or bad. *)
EXTENDS TaskBoardRoles, TLC

\* >>> GAP g1 (warm-up): permute only workers that no constant, action or property tells apart.
\* Juniors are told apart from seniors by Juniors, which ReleaseBySenior
\* names, so a sound set never swaps a junior with a senior. With one junior,
\* only the seniors are left to permute.
WorkerSymmetry == Permutations(Workers \ Juniors)
\* <<< GAP g1
=============================================================================
