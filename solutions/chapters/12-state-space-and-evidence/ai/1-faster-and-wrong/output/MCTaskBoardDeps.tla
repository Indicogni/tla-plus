\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCTaskBoardDeps ---------------------------
(* Model-checking wrapper for TaskBoardDeps, for faster nightly runs.
   Workers are opaque identifiers (model values) that nothing names, so
   any permutation of them maps a reachable state to an equivalent one. *)
EXTENDS TaskBoardDeps, TLC

\* Workers only. First and Second are tasks the spec names, so swapping
\* tasks would change what InOrder says; no constant names a worker.
Symmetry == Permutations(Workers)
=============================================================================
