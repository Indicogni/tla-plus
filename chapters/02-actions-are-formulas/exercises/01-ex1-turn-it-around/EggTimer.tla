\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE EggTimer -------------------------------
(* A kitchen timer that counts down whole minutes from 3 to 0, then can be
   wound back to 3. It abstracts away seconds, the bell and the cook. *)
EXTENDS Naturals

VARIABLE
    left    \* whole minutes left on the timer, 0 to 3

vars == << left >>

TypeOK == left \in 0..3

Init == left = 3

\* One minute passes: the new value of left is one less than the old value.
Countdown ==
    /\ left > 0
\* >>> GAP g1 (warm-up): say the same thing with the primed variable on the left of the equation.
    /\ left - 1 = left'     \* GAP
\* <<< GAP g1

\* Wind the timer back to 3 once it has run out.
Rewind ==
    /\ left = 0
    /\ left' = 3

Next ==
    \/ Countdown
    \/ Rewind

Spec == Init /\ [][Next]_vars

\* The course's check that the timer only ever counts down by one minute, or
\* winds back to 3 once it has run out. It is a property of steps, not of
\* states; chapter 04 explains the brackets. You do not need to change it.
OneMinuteAtATime == [][left' = left - 1 \/ (left = 0 /\ left' = 3)]_vars

\* Witness: one minute left on the timer.
OneLeft == left = 1
=============================================================================
