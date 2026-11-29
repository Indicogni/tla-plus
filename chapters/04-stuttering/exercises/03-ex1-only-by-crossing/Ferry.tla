\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------------- MODULE Ferry ---------------------------------
(* A small car ferry that shuttles across a river. Cars board one at a time,
   the ferry crosses with at least one car aboard, and every car drives off at
   the far side together. It abstracts away tides, tickets and timetables. *)
EXTENDS Naturals

CONSTANT
    Capacity    \* cars the ferry holds; the cfg uses 2, so a crossing can
                \* carry a full deck or a partial one

VARIABLES
    side,       \* the bank the ferry is at: "north" or "south"
    cars        \* cars aboard

vars == << side, cars >>

TypeOK ==
    /\ side \in {"north", "south"}
    /\ cars \in 0..Capacity

Init ==
    /\ side = "north"
    /\ cars = 0

\* One car drives aboard, if there is room.
Board ==
    /\ cars < Capacity
    /\ cars' = cars + 1
    /\ UNCHANGED side

\* The ferry crosses to the other bank, never empty.
Cross ==
    /\ cars > 0
    /\ side' = IF side = "north" THEN "south" ELSE "north"
    /\ UNCHANGED cars

\* Every car aboard drives off.
Unload ==
    /\ cars > 0
    /\ cars' = 0
    /\ UNCHANGED side

Next ==
    \/ Board
    \/ Cross
    \/ Unload

Spec == Init /\ [][Next]_vars

\* Witness: a full deck has reached the south bank.
FullSouth == side = "south" /\ cars = Capacity

\* The harbour master's rule, as an action property: the ferry changes
\* banks only by crossing. Boarding and unloading are none of its business.
\* >>> GAP g1 (warm-up): keep the formula in the box; fix what the property watches.
SideRule == [][Cross]_vars                   \* GAP
\* <<< GAP g1
=============================================================================
