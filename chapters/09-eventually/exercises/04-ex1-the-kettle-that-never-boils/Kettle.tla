\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Kettle -------------------------------
(* An electric kettle. Switch it on and it heats one degree per step until
   it boils; then it clicks off and cools down again. Temperatures are
   abstract steps from 0 (cold) to Boil. It abstracts away the water, the
   element's power and real time. *)
EXTENDS Naturals

CONSTANT Boil   \* the boiling point in abstract steps; the cfg uses 3, so
                \* heating takes several steps and cooling can be cut short

VARIABLES
    power,  \* "on" or "off"
    temp    \* 0 is cold, Boil is boiling

vars == << power, temp >>

TypeOK ==
    /\ power \in {"on", "off"}
    /\ temp \in 0..Boil

Init ==
    /\ power = "off"
    /\ temp = 0

SwitchOn ==
    /\ power = "off"
    /\ temp < Boil
    /\ power' = "on"
    /\ UNCHANGED temp

Heat ==
    /\ power = "on"
    /\ temp < Boil
    /\ temp' = temp + 1
    /\ UNCHANGED power

ClickOff ==
    /\ power = "on"
    /\ temp = Boil
    /\ power' = "off"
    /\ UNCHANGED temp

Cool ==
    /\ power = "off"
    /\ temp > 0
    /\ temp' = temp - 1
    /\ UNCHANGED power

Next ==
    \/ SwitchOn
    \/ Heat
    \/ ClickOff
    \/ Cool

\* >>> GAP g1 (warm-up): the behaviors of the kettle, plus the assumption that a switched-on kettle does not sit there doing nothing.
Spec == Init /\ [][Next]_vars                \* GAP
\* <<< GAP g1

\* Liveness: once switched on, the kettle boils.
OnLeadsToBoil == (power = "on") ~> (temp = Boil)

\* Witness: boiling, which needs a switch and every degree of heating.
Boiling == temp = Boil
=============================================================================
