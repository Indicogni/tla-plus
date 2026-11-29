\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCFerryWait ------------------------------
(* The course's check of your Wait. It starts a ferry with a full deck at the
   north bank and lets it take Wait steps and nothing else. A Wait in which
   nothing about the ferry changes leaves the deck full. Leave this file as
   it is. *)
EXTENDS Ferry

LoadedInit ==
    /\ side = "north"
    /\ cars = Capacity

WaitSpec == LoadedInit /\ [][Wait]_vars

\* The ferry is still at the north bank with every car aboard.
StillLoaded == side = "north" /\ cars = Capacity
=============================================================================
