\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE TeaCupsByThree ----------------------------
(* The solution's TeaCups with a Swap that leans on the number 3: the new
   right is 3 minus the new left. With three lumps it passes the checks of
   TeaCups.cfg (TeaCupsByThree.three.cfg); kept to check that those of
   TeaCups.four.cfg reject it (TeaCupsByThree.four.cfg), and that it loses a
   lump on that tray (TeaCupsByThree.cfg). *)
EXTENDS Naturals

VARIABLES
    left,   \* lumps in the cup that stands on the left
    right   \* lumps in the cup that stands on the right

vars == << left, right >>

TypeOK ==
    /\ left \in 0..3
    /\ right \in 0..3

Init ==
    /\ left = 1
    /\ right = 2

\* Drop one lump from the left cup into the right cup.
MoveLump ==
    /\ left > 0
    /\ left' = left - 1
    /\ right' = right + 1

\* Swap the cups: the cup that stood on the right now stands on the left, and
\* the other way round. Each position ends up with what the other one held.
Swap ==
\* >>> GAP g1 (core): write Swap so that each new value is the other position's old value.
    /\ left' = right
    /\ right' = 3 - left'
\* <<< GAP g1

Next ==
    \/ MoveLump
    \/ Swap

Spec == Init /\ [][Next]_vars

\* No lump appears or vanishes: there are always three in all.
NoneLost == left + right = 3

\* The course's check that every step either drops one lump to the right or
\* really swaps the cups. It is a property of steps, not of states; chapter
\* 04 explains the brackets. You do not need to change it.
SwapsOrMoves ==
    [][\/ left' = left - 1 /\ right' = right + 1
       \/ left' = right /\ right' = left]_vars

\* Witness: all three lumps in the left-hand cup. Lumps only ever move to the
\* right, so getting here needs at least one swap.
AllLeft == left = 3

\* The course's second tray, in TeaCups.four.cfg: the same actions with four
\* lumps, one on the left and three on the right. A Swap that copies the old
\* values keeps four lumps here too; one that leans on the number 3 does not.
\* You do not need to change it.
FourSpec == left = 1 /\ right = 3 /\ [][Next]_vars
NoneLostOfFour == left + right = 4

\* The course's check, also in TeaCups.four.cfg, that whenever the cups hold
\* different numbers of lumps, some step really swaps them. Swapping two
\* equal cups is a step that changes nothing, so it is not required. You do
\* not need to change it.
CanSwap == left /= right => ENABLED (Next /\ left' = right /\ right' = left)
=============================================================================
