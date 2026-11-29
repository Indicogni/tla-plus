\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE Lighthouse -----------------------------
(* A lighthouse lamp that warms up once and then turns its beam round the
   compass forever: north, east, south, west, north. It abstracts away the
   keeper, the weather and how long anything takes. Apart from stuttering
   steps, and since WF_vars(Next) forbids stopping while it can move, it has
   one behavior, a lasso: a stem (the warm-up) and a loop (the sweep). *)
EXTENDS Naturals

Compass == <<"N", "E", "S", "W">>

VARIABLES
    lamp,   \* "off", "warming" or "on"
    beam    \* index into Compass: 1 is north, 2 east, 3 south, 4 west

vars == << lamp, beam >>

TypeOK ==
    /\ lamp \in {"off", "warming", "on"}
    /\ beam \in 1..4

Init ==
    /\ lamp = "off"
    /\ beam = 1

SwitchOn ==
    /\ lamp = "off"
    /\ lamp' = "warming"
    /\ UNCHANGED beam

WarmUp ==
    /\ lamp = "warming"
    /\ lamp' = "on"
    /\ UNCHANGED beam

\* Clockwise by a quarter turn; after west comes north again.
Turn ==
    /\ lamp = "on"
    /\ beam' = (beam % 4) + 1
    /\ UNCHANGED lamp

Next ==
    \/ SwitchOn
    \/ WarmUp
    \/ Turn

\* The last conjunct says the lighthouse does not stop while it can still move.
\* It is an assumption; lesson 09-04 takes it apart.
Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

On == lamp = "on"
North == Compass[beam] = "N"
East == Compass[beam] = "E"

\* The six properties of 09-02, each on the lighthouse.
AlwaysOn == []On
EventuallyOn == <>On
NorthAgainAndAgain == []<>(On /\ North)
SettlesOnNorth == <>[](On /\ North)
StaysOn == <>[]On
EastLeadsToNorth == (On /\ East) ~> (On /\ North)

\* Witness: the beam has gone round to west, which needs the warm-up and three turns.
FacingWest == On /\ Compass[beam] = "W"
=============================================================================
