\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE StopwatchProps ---------------------------
(* Your property for the stopwatch gate. The grader checks Safety on your spec,
   on the reference spec, and on every mutant. *)
EXTENDS Stopwatch

\* >>> GAP g1 (gate): the lap display changes only when the Lap/Reset button is pressed.
Safety == TRUE                               \* GAP
\* <<< GAP g1
=============================================================================
