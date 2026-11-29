\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE Drawbridge ------------------------------
(* A road bridge over a canal that lifts to let boats through, with road
   gates on both banks. It abstracts away the motor, the traffic lights,
   the cars themselves and how long anything takes. *)
EXTENDS Naturals

CONSTANT
    MaxBoats    \* boats that can wait below the bridge; the cfg uses 2, so
                \* one lift can let one boat through or several

VARIABLES
    bridge,     \* "down" (cars cross) or "up" (boats pass)
    gates,      \* the road gates: "open" or "closed"
    boats       \* boats waiting to pass

vars == << bridge, gates, boats >>

\* >>> GAP g1 (stretch): bridge is "down" or "up", gates are "open" or "closed", boats is between 0 and MaxBoats.
TypeOK == TRUE                               \* GAP
\* <<< GAP g1

\* >>> GAP g2 (stretch): the bridge is down, the gates are open, and no boat is waiting.
Init == FALSE                                \* GAP
\* <<< GAP g2

\* >>> GAP g3 (stretch): a boat arrives and waits, if there is room.
ArriveBoat == FALSE                          \* GAP
\* <<< GAP g3

\* >>> GAP g4 (stretch): the gates close. They close only across a lowered bridge's road.
CloseGates == FALSE                          \* GAP
\* <<< GAP g4

\* >>> GAP g5 (stretch): the gates open, but only while the bridge is down.
OpenGates == FALSE                           \* GAP
\* <<< GAP g5

\* >>> GAP g6 (stretch): the bridge lifts, with the gates closed and a boat waiting.
Raise == FALSE                               \* GAP
\* <<< GAP g6

\* >>> GAP g7 (stretch): one boat passes under the lifted bridge.
PassBoat == FALSE                            \* GAP
\* <<< GAP g7

\* >>> GAP g8 (stretch): the bridge comes down. Nothing else happens in the same step.
Lower == FALSE                               \* GAP
\* <<< GAP g8

Next ==
    \/ ArriveBoat
    \/ CloseGates
    \/ OpenGates
    \/ Raise
    \/ PassBoat
    \/ Lower

\* >>> GAP g9 (stretch): the behavior formula.
Spec == Init                                 \* GAP
\* <<< GAP g9

\* >>> GAP g10 (stretch): an invariant: whenever the bridge is up, the gates are closed.
RoadSafe == TRUE                             \* GAP
\* <<< GAP g10

\* >>> GAP g11 (stretch): an action property: the bridge moves only while the gates are closed, before the move and after it.
BridgeBehindGates == TRUE                    \* GAP
\* <<< GAP g11

\* Witness, supplied: a boat waits under the lifted bridge. Reaching it needs
\* a boat, closed gates and a lift.
BoatUnder == bridge = "up" /\ boats > 0
=============================================================================
