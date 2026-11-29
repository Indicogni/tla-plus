\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE ClassifyLift ------------------------------
(* Evidence for classify items 1 and 3 of CP1: which cfg line takes which kind
   of formula. A lift moves between floors and opens its doors. Abstracted
   away: calls, buttons, weight, and time. *)
EXTENDS Naturals

CONSTANT Top \* the top floor; the cfgs use 2, enough for a move up and down

VARIABLES
    floor, \* the floor the lift is at, 0 to Top
    doors  \* "open" or "shut"

vars == << floor, doors >>

TypeOK ==
    /\ floor \in 0..Top
    /\ doors \in {"open", "shut"}

Init ==
    /\ floor = 0
    /\ doors = "shut"

\* Item 1, word for word: an action, because it mentions primed variables.
Rise == floor' = floor + 1 /\ UNCHANGED doors

Up ==
    /\ doors = "shut"
    /\ floor < Top
    /\ Rise

Down ==
    /\ doors = "shut"
    /\ floor > 0
    /\ floor' = floor - 1
    /\ UNCHANGED doors

Open ==
    /\ doors = "shut"
    /\ doors' = "open"
    /\ UNCHANGED floor

Close ==
    /\ doors = "open"
    /\ doors' = "shut"
    /\ UNCHANGED floor

Next ==
    \/ Up
    \/ Down
    \/ Open
    \/ Close

Spec == Init /\ [][Next]_vars

\* Item 3, word for word: a temporal formula, an action property.
MovesShut == [][doors = "shut"]_floor

\* Witness for the passing cfg: the lift has gone up and opened at the top.
OpenAtTop == floor = Top /\ doors = "open"
=============================================================================
