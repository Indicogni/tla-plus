\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Hallway -------------------------------
(* A robot vacuum in a hallway of four floor tiles, numbered 0 to 3. Each
   step it rolls one tile along. It abstracts away dust, the battery and the
   rest of the house. *)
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
    \/ /\ tile > 0
       /\ tile' = tile - 1
\* <<< GAP g1

Next == Roll

Spec == Init /\ [][Next]_vars

\* The course's check that every roll moves the robot by exactly one tile.
\* It is a property of steps, not of states; chapter 04 explains the
\* brackets. You do not need to change it.
OneTileAtATime == [][tile' = tile + 1 \/ tile' = tile - 1]_vars

\* The course's check, in Hallway.rollback.cfg, that from every tile except 0
\* the robot may roll back one tile. "ENABLED A" means "a step of A is
\* possible from this state"; chapter 10 explains it. You do not need to
\* change it.
CanRollBack == tile > 0 => ENABLED (Next /\ tile' = tile - 1)

\* Witness: the robot reaches the far end.
FarEnd == tile = 3
=============================================================================
