\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE MCFerryWrong --------------------------------
(* Two plausible wrong SideRules, kept so that EXPLAIN.md's claims are
   checked: one restates the spec, and one asks only for a loaded ferry. *)
EXTENDS MCFerry

\* "Every step is a step of the real ferry."
SpecRule == [][Next]_vars

\* "Only a loaded ferry changes banks."
LoadedRule == [][cars > 0]_side
=============================================================================
