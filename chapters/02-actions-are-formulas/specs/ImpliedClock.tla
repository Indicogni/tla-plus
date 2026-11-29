\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ImpliedClock -----------------------------
(* HourClock with Tick written as two implications instead of IF-THEN-ELSE.
   "P => Q" is read "P implies Q": it is false only when P is true and Q is
   false. Exactly one left side is true in each state, so this is the same
   clock. *)
EXTENDS Naturals

VARIABLE
    hour    \* the hour the hand points at, 1 to 12

vars == << hour >>

TypeOK == hour \in 1..12

Init == hour = 12

\* The one change from HourClock: two implications, one for each case.
Tick ==
    /\ hour = 12 => hour' = 1
    /\ hour # 12 => hour' = hour + 1

Next == Tick

Spec == Init /\ [][Next]_vars

\* Witness: the clock reaches 11. A Tick that leaves the hour where it is
\* never gets here.
ElevenOClock == hour = 11
=============================================================================
