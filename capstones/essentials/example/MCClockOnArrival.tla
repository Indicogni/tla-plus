\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCClockOnArrival ----------------------
(* Runs the owner's property LinksDie on mutant ClockOnArrival. The property
   text is ResetLinksProps', unchanged: INSTANCE substitutes the mutant's
   constants and variables, which have the same names. *)
EXTENDS ClockOnArrival

Owner == INSTANCE ResetLinksProps

LinksDie == Owner!LinksDie
=============================================================================
