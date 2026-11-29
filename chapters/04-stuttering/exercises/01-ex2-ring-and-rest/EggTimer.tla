\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE EggTimer -------------------------------
(* A wind-up egg timer. You set it, it counts down one tick at a time, and
   at zero it rings once. Then it has nothing left to do. It abstracts away
   the spring, the length of a tick, and turning the dial back. *)
EXTENDS Naturals

CONSTANT
    Start       \* ticks on the dial when the timer is set; the cfg uses 3,
                \* so the countdown has a middle as well as two ends

VARIABLES
    left,       \* ticks left on the dial
    rung        \* TRUE once the bell has rung

vars == << left, rung >>

TypeOK ==
    /\ left \in 0..Start
    /\ rung \in BOOLEAN

Init ==
    /\ left = Start
    /\ rung = FALSE

\* The dial moves one tick toward zero.
Tick ==
    /\ left > 0
    /\ left' = left - 1
    /\ UNCHANGED rung

\* At zero, the bell rings, once.
Ring ==
    /\ left = 0
    /\ ~rung
    /\ rung' = TRUE
    /\ UNCHANGED left

\* >>> GAP g1 (core): after the bell has rung, the timer may take steps that change nothing. Only then.
Done ==
    /\ FALSE                                 \* GAP
    /\ UNCHANGED vars
\* <<< GAP g1

Next ==
    \/ Tick
    \/ Ring
    \/ Done

Spec == Init /\ [][Next]_vars

\* Witness: the egg is ready.
Rung == rung
=============================================================================
