\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for the CP1 twin (laptop lockers). The engine copies this
   file to GateHidden.tla and checks it against the learner's spec. Deadlock
   checking stays on: a bank where nothing can ever happen again is a bug,
   because with these rules some student or the IT desk can always act.
   The two invariants pin the counts and the light; the action property and
   the ENABLED invariant pin the moves themselves, which the counts alone
   cannot see (a wrong move can land on a state the right moves also
   reach). *)
EXTENDS LaptopLockers

\* @lesson 03-05
AllAccounted == stored + lent + atDesk = Laptops

\* @lesson 03-05
LightHonest == light = "green" <=> stored > 0

\* Every step that moves a laptop is one of the four moves the requirement
\* allows, and moves one laptop: "Nothing else moves a laptop."
\* @lesson 02-03
OnlyAllowedMoves ==
    [][ \/ /\ stored > 0
           /\ stored' = stored - 1 /\ lent' = lent + 1 /\ atDesk' = atDesk
        \/ /\ lent > 0 /\ stored < Lockers
           /\ stored' = stored + 1 /\ lent' = lent - 1 /\ atDesk' = atDesk
        \/ /\ lent > 0
           /\ lent' = lent - 1 /\ atDesk' = atDesk + 1 /\ stored' = stored
        \/ /\ atDesk > 0 /\ stored < Lockers
           /\ atDesk' = atDesk - 1 /\ stored' = stored + 1 /\ lent' = lent
      ]_<<stored, lent, atDesk>>

\* Each move can happen whenever the requirement says it may: no guard is
\* stronger than the prose.
\* @lesson 02-04
MovesWhenAllowed ==
    /\ stored > 0 => ENABLED Borrow
    /\ (lent > 0 /\ stored < Lockers) => ENABLED GiveBack
    /\ lent > 0 => ENABLED ReportFault
    /\ (atDesk > 0 /\ stored < Lockers) => ENABLED Fix

\* @lesson 03-03
BankEmptySeen == stored = 0 /\ light = "red"

\* @lesson 03-03
AllAtDeskSeen == atDesk = Laptops

\* @lesson 03-03
StudentWaitsAtFullBank == stored = Lockers /\ lent > 0
=============================================================================
