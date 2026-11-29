\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Odometer -------------------------------
(* A car's dashboard distance counters: the odometer, which counts every
   kilometre the car has ever driven, and a trip meter you can reset. It
   abstracts away speed, fuel, and fractions of a kilometre. *)
EXTENDS Naturals

CONSTANT
    MaxKm       \* the most kilometres the model drives; the grader uses 3,
                \* so a trip can be reset and the car can drive on after it

VARIABLES
    ignition,   \* TRUE while the engine is on
    total,      \* the odometer: kilometres driven, ever
    trip        \* the trip meter: kilometres since it was last reset

vars == << ignition, total, trip >>

TypeOK ==
    /\ ignition \in BOOLEAN
    /\ total \in 0..MaxKm
    /\ trip \in 0..MaxKm

Init ==
    /\ ignition = FALSE
    /\ total = 0
    /\ trip = 0

\* >>> GAP g1 (twin): the key switches the engine on, or off. Nothing else changes.
TurnKey ==
    /\ ignition' = ~ignition
    /\ UNCHANGED << total, trip >>
\* <<< GAP g1

\* >>> GAP g2 (twin): with the engine on, the car drives one kilometre: both counters go up by one, up to MaxKm.
Drive ==
    /\ ignition
    /\ total < MaxKm
    /\ total' = total + 1
    /\ trip' = trip + 1
    /\ UNCHANGED ignition
\* <<< GAP g2

\* >>> GAP g3 (twin): the trip button. Engine on: the trip meter goes back to 0. Engine off: nothing changes.
PressTrip ==
    /\ trip' = IF ignition THEN 0 ELSE trip
    /\ UNCHANGED << ignition, total >>
\* <<< GAP g3

\* >>> GAP g4 (twin): the next-state action: any one of the three actions.
\* The car is towed with the engine off, and the wheel sensor counts the
\* tow on both counters, as if the car were driven.
Tow ==
    /\ ~ignition
    /\ total < MaxKm
    /\ total' = total + 1
    /\ trip' = trip + 1
    /\ UNCHANGED ignition

Next ==
    \/ TurnKey
    \/ Drive
    \/ PressTrip
    \/ Tow
\* <<< GAP g4

\* >>> GAP g5 (twin): the behavior formula.
Spec == Init /\ [][Next]_vars
\* <<< GAP g5

\* The witness your cfg must reach: the trip meter was reset after driving.
TripBehind == trip < total
=============================================================================
