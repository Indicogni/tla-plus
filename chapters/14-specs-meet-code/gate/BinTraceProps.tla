\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE BinTraceProps ------------------------------
(* Your property and your answer for gate 14. The grader checks Safety on
   your TraceSpec, on the reference, and on every mutant, all replaying the
   same log, and it checks Divergence against what really happens. *)
EXTENDS BinTrace

\* >>> GAP g1 (gate): the warehouse's rule: no bin ever holds less than nothing.
Safety == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (gate): which log diverges, and the first entry no behavior can match: <<"north" or "south", entry>>.
Divergence == <<"none", 0>>                  \* GAP
\* <<< GAP g2
=============================================================================
