\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCFerryWait ------------------------------
(* The course's check of your Wait. It starts the ferry in every state
   TypeOK allows, at either bank with any number of cars aboard, and lets it
   take Wait steps and nothing else. If nothing about the ferry changes in a
   Wait step, no step of this model changes anything. Leave this file as
   it is. *)
EXTENDS Ferry

WaitSpec == TypeOK /\ [][Wait]_vars

\* Every step leaves both variables as they were.
NothingMoves == [][UNCHANGED vars]_vars
=============================================================================
