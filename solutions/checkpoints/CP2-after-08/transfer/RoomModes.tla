\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE RoomModes -------------------------------
(* Evidence for transfer probe 1 of CP2. A smart-home hub sets each room's
   heating mode. It starts with every room off, and any room's mode may
   change at any time, so every function in [Rooms -> Modes] is reachable
   and the reachable states are exactly those functions. Abstracted away:
   temperatures, schedules, people. *)

CONSTANT Rooms   \* model values; the cfg uses the probe's four rooms, since
                 \* their count is what the probe asks about

Modes == {"off", "heat", "cool"}

VARIABLE mode    \* the mode of each room

vars == << mode >>

TypeOK == mode \in [Rooms -> Modes]

Init == mode = [r \in Rooms |-> "off"]

\* Someone changes one room's mode.
Set(r, m) ==
    /\ mode[r] # m
    /\ mode' = [mode EXCEPT ![r] = m]

Next == \E r \in Rooms, m \in Modes : Set(r, m)

Spec == Init /\ [][Next]_vars

\* Witness: the hub can heat one room while it cools another.
Mixed == \E r, s \in Rooms : mode[r] = "heat" /\ mode[s] = "cool"
=============================================================================
