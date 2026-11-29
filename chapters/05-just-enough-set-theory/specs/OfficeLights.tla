\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE OfficeLights -----------------------------
(* An office's lights, one switch per floor and room: a function of two
   arguments, which is a function whose domain is a set of pairs. Used in
   lesson 05-02 to show the notation, with a domain that is neither the
   Core exercise's nor the gate's. It abstracts away timers, sensors and
   the people who flip the switches. *)
CONSTANTS
    Floors,  \* the floors; the cfg uses the model values ground and first
    Rooms    \* the rooms on every floor; the cfg uses east and west

VARIABLES
    light    \* light[f, r] is "on" or "off"

vars == << light >>

\* One switch for every pair of a floor and a room.
TypeOK == light \in [Floors \X Rooms -> {"on", "off"}]
Init   == light = [x \in Floors \X Rooms |-> "off"]

\* light[f, r] means light[<<f, r>>]: one entry, at one pair.
Flip(f, r) ==
    light' = [light EXCEPT ![f, r] = IF @ = "on" THEN "off" ELSE "on"]

Next == \E f \in Floors, r \in Rooms : Flip(f, r)

Spec == Init /\ [][Next]_vars

\* Exactly one entry changes per step: every other pair keeps its value.
OneSwitchAtATime ==
    [][\E x \in Floors \X Rooms :
         \A y \in Floors \X Rooms : y # x => light'[y] = light[y]]_vars

\* Witness: every light in the building is on.
AllOn == \A x \in Floors \X Rooms : light[x] = "on"
=============================================================================
