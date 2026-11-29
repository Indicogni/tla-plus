\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE Lighthouse -----------------------------
(* The lighthouse from lesson 09-02: the lamp warms up once, then the beam
   turns round the compass forever. It abstracts away the keeper, the
   weather and how long anything takes. *)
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
\* Lesson 09-04 shows what goes wrong without it.
Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

On == lamp = "on"
North == Compass[beam] = "N"

\* The harbour master's requirement: "ships must see the beam point north
\* again and again, for as long as the light runs."
\* >>> GAP g1 (warm-up): change the operators, not the state predicate: the beam points north (with the lamp on) again and again.
SweepsNorth == <>[](On /\ North)            \* GAP
\* <<< GAP g1

\* Witness: the beam has gone round to west, which needs the warm-up and three turns.
FacingWest == On /\ Compass[beam] = "W"
=============================================================================
