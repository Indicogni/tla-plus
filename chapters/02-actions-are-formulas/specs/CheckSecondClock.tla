\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE CheckSecondClock ---------------------------
(* CheckFirstClock with its two conjuncts swapped: the value of hour' first,
   then the filter. Same formula in the logic. Kept to show that TLC accepts
   this order. *)
EXTENDS Naturals

VARIABLE
    hour    \* the hour the hand points at, 1 to 12

vars == << hour >>

TypeOK == hour \in 1..12

Init == hour = 12

\* The one change from CheckFirstClock: the filter comes second.
Tick ==
    /\ hour' = IF hour = 12 THEN 1 ELSE hour + 1
    /\ hour' # hour

Next == Tick

Spec == Init /\ [][Next]_vars

\* Witness: the clock reaches 11 only after eleven ticks from 12, so a clock
\* whose Tick does nothing, or jumps, does not get here the same way.
ElevenOClock == hour = 11
=============================================================================
