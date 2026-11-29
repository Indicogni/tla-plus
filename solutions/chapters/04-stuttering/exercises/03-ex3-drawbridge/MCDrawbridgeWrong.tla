\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCDrawbridgeWrong ---------------------------
(* Two plausible wrong BridgeBehindGates, kept so that EXPLAIN.md's claims are
   checked: each states one half of "before the move and after it", and each
   misses one of the course's hurried operators. *)
EXTENDS MCDrawbridge

\* The gates are closed before the move; nothing about after.
BeforeOnly == [][gates = "closed"]_bridge

\* The gates are closed after the move; nothing about before.
AfterOnly == [][gates' = "closed"]_bridge
=============================================================================
