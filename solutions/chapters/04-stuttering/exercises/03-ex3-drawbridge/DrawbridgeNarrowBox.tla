\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE DrawbridgeNarrowBox ---------------------------
(* A wrong answer, committed: the solved drawbridge with a box that leaves
   boats out of its subscript. It allows a step that changes only boats, to
   any value, yet TLC explores only Next steps, so every check still passes. *)
EXTENDS Drawbridge

NarrowSpec == Init /\ [][Next]_<< bridge, gates >>
=============================================================================
