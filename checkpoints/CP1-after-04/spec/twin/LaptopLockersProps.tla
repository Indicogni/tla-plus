\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE LaptopLockersProps -------------------------
(* Your two properties for the laptop lockers. The grader checks Safety on
   your spec, on the reference spec, and on every mutant.
   LaptopLockersProps.cfg checks both on your spec. The nine MCShortcuts cfgs
   check both on your Next plus one extra move: OneAtATime must reject eight
   moves that each shift two laptops, and accept one that shifts a single
   laptop (loan). *)
EXTENDS LaptopLockers

\* >>> GAP g1 (checkpoint): no laptop is ever lost or counted twice, and the light never lies. State it in terms of the variables and the constants.
Safety == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (checkpoint): laptops move one at a time. This one is a rule about steps, not states.
OneAtATime == TRUE                           \* GAP
\* <<< GAP g2
=============================================================================
