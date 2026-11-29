\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------------- MODULE Garage --------------------------------
(* The contract for a car park's gate controller. The barrier lets a car in
   only while a space is free, a car leaving frees a space, and the count of
   free spaces survives a reboot of the controller. Abstracted away: which
   car is which, payment, the sensors, and how the count is stored. *)
EXTENDS Naturals

CONSTANT Spaces     \* the spaces in the car park; the cfg uses 3, the log's car park

VARIABLES
    free,   \* the free spaces, as the controller must count them
    up      \* TRUE while the controller runs; the barrier stays shut while it is down

vars == << free, up >>

TypeOK ==
    /\ free \in 0..Spaces
    /\ up \in BOOLEAN

Init ==
    /\ free = Spaces
    /\ up = TRUE

Enter ==
    /\ up
    /\ free > 0
    /\ free' = free - 1
    /\ UNCHANGED up

Leave ==
    /\ up
    /\ free < Spaces
    /\ free' = free + 1
    /\ UNCHANGED up

\* The controller goes down. The count is kept.
Crash ==
    /\ up
    /\ up' = FALSE
    /\ UNCHANGED free

\* The controller comes back with the count it had.
Recover ==
    /\ ~up
    /\ up' = TRUE
    /\ UNCHANGED free

Next ==
    \/ Enter
    \/ Leave
    \/ Crash
    \/ Recover

Spec == Init /\ [][Next]_vars
=============================================================================
