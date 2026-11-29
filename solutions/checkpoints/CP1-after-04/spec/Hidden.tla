\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for checkpoint CP1 (bike dock). The engine copies this file
   to GateHidden.tla and checks it against the learner's spec. Deadlock
   checking stays on: a station where nothing can ever happen again is a
   bug, because with these rules some rider or mechanic can always act.
   The two invariants pin the counts and the sign; the action property and
   the ENABLED invariant pin the moves themselves, which the counts alone
   cannot see (the model has few count states, and a wrong move can land
   on a state the right moves also reach). *)
EXTENDS BikeDock

\* @lesson 03-05
AllAccounted == docked + riding + shed = Fleet

\* @lesson 03-05
SignHonest == sign = "bikes" <=> docked > 0

\* Every step that moves a bike is one of the four moves the requirement
\* allows, and moves one bike: "Nothing else moves a bike."
\* @lesson 02-03
OnlyAllowedMoves ==
    [][ \/ /\ docked > 0
           /\ docked' = docked - 1 /\ riding' = riding + 1 /\ shed' = shed
        \/ /\ riding > 0 /\ docked < Slots
           /\ docked' = docked + 1 /\ riding' = riding - 1 /\ shed' = shed
        \/ /\ riding > 0
           /\ riding' = riding - 1 /\ shed' = shed + 1 /\ docked' = docked
        \/ /\ shed > 0 /\ docked < Slots
           /\ shed' = shed - 1 /\ docked' = docked + 1 /\ riding' = riding
      ]_<<docked, riding, shed>>

\* Each move can happen whenever the requirement says it may: no guard is
\* stronger than the prose.
\* @lesson 02-04
MovesWhenAllowed ==
    /\ docked > 0 => ENABLED Rent
    /\ (riding > 0 /\ docked < Slots) => ENABLED Return
    /\ riding > 0 => ENABLED ReportBroken
    /\ (shed > 0 /\ docked < Slots) => ENABLED Repair

\* @lesson 03-03
DockEmptySeen == docked = 0 /\ sign = "empty"

\* @lesson 03-03
AllInShedSeen == shed = Fleet

\* @lesson 03-03
RiderWaitsAtFullDock == docked = Slots /\ riding > 0
=============================================================================
