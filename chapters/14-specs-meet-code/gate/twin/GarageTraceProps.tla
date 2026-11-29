\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE GarageTraceProps ----------------------------
(* Your property and your answer for the gate 14 twin. The grader checks
   Safety on your TraceSpec, on the reference, and on every mutant, all
   replaying the same log, and it checks Divergence against what happens. *)
EXTENDS GarageTrace

\* >>> GAP g1 (gate): the operator's rule: no level ever holds more cars than it has spaces.
Safety == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (gate): which log diverges, and the first entry no behavior can match: <<"east" or "west", entry>>.
Divergence == <<"none", 0>>                  \* GAP
\* <<< GAP g2
=============================================================================
