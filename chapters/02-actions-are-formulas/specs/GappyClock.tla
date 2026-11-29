\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE GappyClock ------------------------------
(* ImpliedClock with the first implication deleted. Nothing now says what
   follows 12. In the logic, from 12 the new hour can be anything, because an
   implication whose left side is false is true. It starts at 1 instead of 12,
   so that TLC has eleven good ticks to compute before it reaches 12. Kept to
   show what TLC does. *)
EXTENDS Naturals

VARIABLE
    hour    \* the hour the hand points at, 1 to 12

vars == << hour >>

TypeOK == hour \in 1..12

Init == hour = 1    \* the one other change: start at 1

\* Changed from ImpliedClock: the case for 12 is gone.
Tick ==
    /\ hour # 12 => hour' = hour + 1

Next == Tick

Spec == Init /\ [][Next]_vars

=============================================================================
