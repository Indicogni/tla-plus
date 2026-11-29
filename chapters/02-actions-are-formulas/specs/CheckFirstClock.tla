\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE CheckFirstClock ---------------------------
(* HourClock with one more conjunct in Tick, written first: the new hour must
   differ from the old one. In the logic the extra conjunct changes nothing,
   since every tick moves the hand anyway. It is kept to show what TLC does
   with a filter on a primed variable placed before that variable's value. *)
EXTENDS Naturals

VARIABLE
    hour    \* the hour the hand points at, 1 to 12

vars == << hour >>

TypeOK == hour \in 1..12

Init == hour = 12

\* The one change from HourClock: a filter on hour' comes before its value.
\* "#" is read "is not equal to".
Tick ==
    /\ hour' # hour
    /\ hour' = IF hour = 12 THEN 1 ELSE hour + 1

Next == Tick

Spec == Init /\ [][Next]_vars

\* Witness: the clock reaches 11 only after eleven ticks from 12, so a clock
\* whose Tick does nothing, or jumps, does not get here the same way.
ElevenOClock == hour = 11
=============================================================================
