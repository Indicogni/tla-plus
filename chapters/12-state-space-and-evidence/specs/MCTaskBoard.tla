\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCTaskBoard -----------------------------
(* The model-checking wrapper for TaskBoard: the symmetry sets. They live
   here, not in TaskBoard.tla, because they are claims about how we check
   the spec, not part of the system. *)
EXTENDS TaskBoard, TLC

\* Swapping any two workers turns a reachable state into a reachable state
\* with the same future, because no action or property names a worker.
WorkerSymmetry == Permutations(Workers)
=============================================================================
