\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE HallwayNoGuard ----------------------------
(* The solution's Hallway with the guard of the second disjunct deleted.
   Kept to check the claim that the robot then rolls off tile 0 and TypeOK
   fails. *)
EXTENDS Naturals

VARIABLE
    tile    \* the tile the robot is on, 0 to 3

vars == << tile >>

TypeOK == tile \in 0..3

Init == tile = 0

\* Each disjunct is one way the robot may roll. A disjunct carries its own
\* guard: the condition under which that way is possible.
Roll ==
    \/ /\ tile < 3
       /\ tile' = tile + 1
\* >>> GAP g1 (warm-up): or, when it is not on tile 0, it may roll back one tile.
    \/ tile' = tile - 1
\* <<< GAP g1

Next == Roll

Spec == Init /\ [][Next]_vars

\* The course's check that every roll moves the robot by exactly one tile.
\* It is a property of steps, not of states; chapter 04 explains the
\* brackets. You do not need to change it.
OneTileAtATime == [][tile' = tile + 1 \/ tile' = tile - 1]_vars

\* Witness: the robot reaches the far end.
FarEnd == tile = 3
=============================================================================
