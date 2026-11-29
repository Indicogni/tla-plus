\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCTaskBoardDeps ---------------------------
(* Model-checking wrapper for TaskBoardDeps, for faster nightly runs.
   Workers and tasks are opaque identifiers (model values), so any
   permutation of them maps a reachable state to an equivalent one. *)
EXTENDS TaskBoardDeps, TLC

\* Symmetry over both identifier sets.
Symmetry == Permutations(Workers) \cup Permutations(Tasks)
=============================================================================
