\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCKeepOldLinks ------------------------
(* Runs the owner's property OneLiveLink on mutant KeepOldLinks. The property
   text is ResetLinksProps', unchanged: INSTANCE substitutes the mutant's
   constants and variables, which have the same names. *)
EXTENDS KeepOldLinks

Owner == INSTANCE ResetLinksProps

OneLiveLink == Owner!OneLiveLink
=============================================================================
