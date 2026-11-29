\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCLighthouse ----------------------------
(* The course's own checks of the SweepsNorth you write. Two broken
   lighthouses. The jammed one warms up, points north once, turns to east
   and jams there. Ships see north once and never again, so your
   SweepsNorth must fail there. The dark one has a dead bulb: the lens
   turns round the compass for ever, but the lamp never comes on, so no
   ship ever sees the beam. Your SweepsNorth must fail there too, which it
   does only if it still says the lamp is on. The blinking one has a
   faulty timer that switches the lamp off whenever the beam faces north:
   the lamp is on again and again, and the beam faces north again and
   again, but never both at once. Your SweepsNorth must fail there too,
   which it does only if On and North stay in one predicate. Leave this
   file as it is. *)
EXTENDS Lighthouse

\* The beam turns only while it is still pointing north.
JammedTurn ==
    /\ Turn
    /\ beam = 1

JammedNext ==
    \/ SwitchOn
    \/ WarmUp
    \/ JammedTurn

JammedSpec == Init /\ [][JammedNext]_vars /\ WF_vars(JammedNext)

\* The lens turns with the lamp off, and nobody ever switches it on.
DarkTurn ==
    /\ lamp = "off"
    /\ beam' = (beam % 4) + 1
    /\ UNCHANGED lamp

DarkSpec == Init /\ [][DarkTurn]_vars /\ WF_vars(DarkTurn)

\* The lens turns, and the lamp is off exactly when the beam faces north.
BlinkTurn ==
    /\ beam' = (beam % 4) + 1
    /\ lamp' = IF Compass[beam'] = "N" THEN "off" ELSE "on"

BlinkSpec == Init /\ [][BlinkTurn]_vars /\ WF_vars(BlinkTurn)
=============================================================================
