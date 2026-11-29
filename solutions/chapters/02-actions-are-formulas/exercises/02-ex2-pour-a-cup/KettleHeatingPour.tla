\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE KettleHeatingPour --------------------------
(* The solution's Kettle with a Pour that may also pour while the kettle
   heats, as long as a cup stays in. NeverDry still holds, because the last
   cup never goes while heating. Kept to check that PourOneCup in
   Kettle.cfg rejects it. *)
EXTENDS Naturals

VARIABLES
    power,  \* "on" while heating, "off" otherwise
    water,  \* cups of water in the kettle, 0 to 2
    temp    \* "cold" or "hot"

vars == << power, water, temp >>

TypeOK ==
    /\ power \in {"on", "off"}
    /\ water \in 0..2
    /\ temp \in {"cold", "hot"}

Init ==
    /\ power = "off"
    /\ water = 0
    /\ temp = "cold"

\* Add a cup of cold water. Whatever was in there is now cold again.
Fill ==
    /\ power = "off"
    /\ water < 2
    /\ water' = water + 1
    /\ temp' = "cold"
    /\ UNCHANGED power

SwitchOn ==
    /\ power = "off"
    /\ water > 0
    /\ temp = "cold"
    /\ power' = "on"
    /\ UNCHANGED << water, temp >>

\* The water boils and the kettle switches itself off.
Boil ==
    /\ power = "on"
    /\ power' = "off"
    /\ temp' = "hot"
    /\ UNCHANGED water

\* Pour out one cup. You can pour only while the kettle is switched off.
\* Pouring changes how much water there is, and nothing else.
Pour ==
\* >>> GAP g1 (core): write Pour: its guards, its change, and what it leaves alone.
    /\ power = "off" \/ water > 1
    /\ water > 0
    /\ water' = water - 1
    /\ UNCHANGED << power, temp >>
\* <<< GAP g1

Next ==
    \/ Fill
    \/ SwitchOn
    \/ Boil
    \/ Pour

Spec == Init /\ [][Next]_vars

\* The requirement: the kettle never heats with no water in it.
NeverDry == power = "on" => water > 0

\* The course's check that the water level goes down only by one cup at a
\* time, only while the kettle is switched off, and only with the power and
\* the temperature left as they were. It is a property of steps, not of
\* states; chapter 04 explains the brackets. You do not need to change it.
PourOneCup ==
    [][water' < water =>
         (power = "off" /\ water' = water - 1 /\ UNCHANGED << power, temp >>)]_vars

\* Witness: hot water poured to the last drop. Filling makes the water cold,
\* so only pouring empties a kettle of hot water.
PouredItAll == water = 0 /\ temp = "hot"

\* The course's check, in Kettle.pour.cfg, that whenever the kettle is off
\* and holds water, some step pours out one cup. You do not need to change it.
CanPour == power = "off" /\ water > 0 => ENABLED (Next /\ water' = water - 1)
=============================================================================
