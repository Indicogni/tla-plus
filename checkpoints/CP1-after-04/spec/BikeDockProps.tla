\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE BikeDockProps ----------------------------
(* Your two properties for the bike dock. The grader checks Safety on your
   spec, on the reference spec, and on every mutant. BikeDockProps.cfg checks
   both on your spec. The nine MCShortcuts cfgs check both on your Next plus
   one extra move: OneAtATime must reject eight moves that each shift two
   bikes, and accept one that shifts a single bike (handout). *)
EXTENDS BikeDock

\* >>> GAP g1 (checkpoint): no bike is ever lost or counted twice, and the sign never lies. State it in terms of the variables and the constants.
Safety == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (checkpoint): bikes move one at a time. This one is a rule about steps, not states.
OneAtATime == TRUE                           \* GAP
\* <<< GAP g2
=============================================================================
