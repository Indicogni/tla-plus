\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCTwoStepReset ------------------------
(* Runs the owner's property AtMostOnce on mutant TwoStepReset. The property
   text is ResetLinksProps', unchanged: INSTANCE substitutes the mutant's
   constants and variables, which have the same names. *)
EXTENDS TwoStepReset

Owner == INSTANCE ResetLinksProps

AtMostOnce == Owner!AtMostOnce
=============================================================================
