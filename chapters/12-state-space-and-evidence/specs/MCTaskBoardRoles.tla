\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCTaskBoardRoles ---------------------------
(* The symmetry set a teammate copied from MCTaskBoard into the checks of
   TaskBoardRoles. *)
EXTENDS TaskBoardRoles, TLC

\* Copied from MCTaskBoard. Unsound here: swapping a junior with a senior
\* changes what the state means, because ReleaseBySenior names Juniors.
AllWorkersSymmetry == Permutations(Workers)
=============================================================================
