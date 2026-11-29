\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE ClassifyNoSubscript --------------------------
(* Evidence for classify item 6 of CP1: [] applied to an action with no
   subscript. SANY rejects the module, so TLC never runs. *)
EXTENDS Naturals

VARIABLE n

Init == n = 0

Next == n' = n + 1

Spec == Init /\ []Next
=============================================================================
