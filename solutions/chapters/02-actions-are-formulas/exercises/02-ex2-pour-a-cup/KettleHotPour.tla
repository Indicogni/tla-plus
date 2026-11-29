\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE KettleHotPour ----------------------------
(* The solution's Kettle with Pour's guard on power deleted. Kept to check
   the claim that pouring the last cup from a heating kettle breaks NeverDry. *)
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

\* Witness: hot water poured to the last drop. Filling makes the water cold,
\* so only pouring empties a kettle of hot water.
PouredItAll == water = 0 /\ temp = "hot"
=============================================================================
