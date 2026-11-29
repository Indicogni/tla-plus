\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ChargingStation ----------------------------
(* One charger shared by N parking bays at a small depot. A car in a bay
   asks for a charge at most once at a time. A controller walks round the
   bays in a fixed order: when the charger is free it plugs in the car whose
   turn it is, or moves the turn on if that bay is not asking. While no car
   is plugged in, the grid operator may cut the charger's power to shed load,
   and the power comes back by itself. It abstracts away charge levels, power
   limits, faults and how long a charge or a power cut takes. *)
EXTENDS Naturals

CONSTANT N  \* bays, numbered 1..N; the grader uses 3, enough for one bay
            \* to sit between two others that keep charging

Bays == 1..N

\* The bay after c, wrapping round from N to 1.
Succ(c) == IF c = N THEN 1 ELSE c + 1

VARIABLES
    queued,     \* the set of bays whose car is asking for a charge
    turn,       \* the bay the controller is looking at
    charging,   \* the bay whose car is charging, or 0 while the charger is free
    powered     \* FALSE while the grid operator has cut the charger's power

vars == << queued, turn, charging, powered >>

\* >>> GAP g1 (gate): the type of each variable.
TypeOK == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (gate): no car asking, the controller looking at bay 1, the charger free and powered.
Init == FALSE                                \* GAP
\* <<< GAP g2

\* >>> GAP g3 (gate): the car in bay c asks for a charge, if it is not asking already and not charging.
Arrive(c) == FALSE                           \* GAP
\* <<< GAP g3

\* >>> GAP g4 (gate): the charger is free and powered, and the car whose turn it is is asking: plug it in.
Plug == FALSE                                \* GAP
\* <<< GAP g4

\* >>> GAP g5 (gate): the charger is free and the car whose turn it is is not asking: move the turn on, powered or not.
Pass == FALSE                                \* GAP
\* <<< GAP g5

\* >>> GAP g6 (gate): the charge finishes; the charger is free again and the turn moves on.
Unplug == FALSE                              \* GAP
\* <<< GAP g6

\* >>> GAP g7 (gate): while no car is plugged in, the grid operator cuts the charger's power.
PowerCut == FALSE                            \* GAP
\* <<< GAP g7

\* >>> GAP g8 (gate): the power comes back.
PowerBack == FALSE                           \* GAP
\* <<< GAP g8

Next ==
    \/ \E c \in Bays : Arrive(c)
    \/ Plug
    \/ Pass
    \/ Unplug
    \/ PowerCut
    \/ PowerBack

\* >>> GAP g9 (gate): the behavior spec, with the fairness that makes every asking car charge, and only fairness you can name a mechanism for.
Spec == Init /\ [][Next]_vars                \* GAP
\* <<< GAP g9

\* Witness your cfg must reach: one car charges while every other bay is asking.
FullLot == charging # 0 /\ queued = Bays \ {charging}
=============================================================================
