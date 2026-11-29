\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE Thermostat -----------------------------
(* A teammate's copy of Thermostat. TLC reports a deadlock, and the teammate
   cannot see why: every action looks fine. Write TypeOK and let TLC point at
   the state where things first go wrong. *)
EXTENDS Naturals

CONSTANTS
    Target, \* the temperature we aim for, in degrees; the cfg uses 20
    Band    \* how far the room may drift either side; the cfg uses 2,
            \* which gives five temperatures, enough for the room to
            \* both warm and cool between two switches of the heater

\* A thermostat with no band, or a band wider than the target, is a typo in the
\* cfg, not a design. TLC checks this before it explores a single state.
ASSUME Band \in 1..Target

VARIABLES
    temp,   \* the room temperature in degrees
    heater  \* "on" or "off"

vars == << temp, heater >>

\* What kind of value each variable holds. Nothing more.
\* >>> GAP g1 (warm-up): temp is a natural number, and heater is one of the two strings "on" and "off".
TypeOK ==
    /\ temp \in Nat
    /\ heater \in {"on", "off"}
\* <<< GAP g1

Init ==
    /\ temp = Target
    /\ heater = "off"

\* The controller reacts at the edge of the band before the room drifts past
\* it. That is the abstraction: the controller is faster than the room.
Warm ==
    /\ heater = "on"
    /\ temp < Target + Band
    /\ temp' = temp + 1
    /\ UNCHANGED heater

Cool ==
    /\ heater # "on"
    /\ temp > Target - Band
    /\ temp' = temp - 1
    /\ UNCHANGED heater

SwitchOn ==
    /\ heater = "off"
    /\ temp <= Target - Band
    /\ heater' = "on"
    /\ UNCHANGED temp

SwitchOff ==
    /\ heater = "on"
    /\ temp >= Target + Band
    /\ heater' = "of"
    /\ UNCHANGED temp

Next ==
    \/ Warm
    \/ Cool
    \/ SwitchOn
    \/ SwitchOff

Spec == Init /\ [][Next]_vars

\* The requirement: the room stays inside the comfort band.
Comfortable == temp \in (Target - Band)..(Target + Band)

\* Witnesses: the heater really runs, and it really warms the room to the top.
HeaterRuns == heater = "on"
WarmedToTop == heater = "on" /\ temp = Target + Band
=============================================================================
