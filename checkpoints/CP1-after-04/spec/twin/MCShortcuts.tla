\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCShortcuts ------------------------------
(* Nine moves a teammate proposed for the laptop lockers, each added to
   your Next. Every one keeps every laptop counted and the light honest, so
   Safety has nothing to object to. The first eight move two laptops in one
   step, and their cfgs expect OneAtATime to be violated (some of them also
   take a route the requirement does not have; their cfgs judge only the
   count). DeskLoan moves one laptop along a route the requirement does not
   have, and its cfg expects OneAtATime to hold: that route breaks "nothing
   else moves a laptop", which the grader's hidden checks judge, not "one at
   a time". Do not edit this module. *)
EXTENDS LaptopLockersProps

\* The IT desk's cart holds two laptops, so Fix stores two at once.
CartFix ==
    /\ atDesk >= 2
    /\ stored + 2 <= Lockers
    /\ atDesk' = atDesk - 2
    /\ stored' = stored + 2
    /\ light' = "green"
    /\ UNCHANGED lent

\* Two students on one card: two laptops leave the bank in one step.
PairBorrow ==
    /\ stored >= 2
    /\ stored' = stored - 2
    /\ lent' = lent + 2
    /\ light' = IF stored' > 0 THEN "green" ELSE "red"
    /\ UNCHANGED atDesk

\* Two students come back together, one with a faulty laptop: one laptop goes
\* into a locker and the other to the IT desk, in one step.
PairGiveBack ==
    /\ lent >= 2
    /\ stored < Lockers
    /\ lent' = lent - 2
    /\ stored' = stored + 1
    /\ atDesk' = atDesk + 1
    /\ light' = "green"

\* A student stores a laptop and the IT desk stores a mended one, in one step.
DoubleStore ==
    /\ lent > 0
    /\ atDesk > 0
    /\ stored + 2 <= Lockers
    /\ lent' = lent - 1
    /\ atDesk' = atDesk - 1
    /\ stored' = stored + 2
    /\ light' = "green"

\* The IT desk brings out two mended laptops in one step: one into a free
\* locker, the other straight to a student.
TwoFromDesk ==
    /\ atDesk >= 2
    /\ stored < Lockers
    /\ atDesk' = atDesk - 2
    /\ stored' = stored + 1
    /\ lent' = lent + 1
    /\ light' = "green"

\* Two students arrive together: one takes a laptop from a locker and the IT
\* desk lends the other a mended laptop straight from the desk, in one step.
CrowdBorrow ==
    /\ stored > 0
    /\ atDesk > 0
    /\ stored' = stored - 1
    /\ atDesk' = atDesk - 1
    /\ lent' = lent + 2
    /\ light' = IF stored' > 0 THEN "green" ELSE "red"

\* The IT desk takes a stored laptop for an update just as a student takes
\* another from its locker, in one step.
RecallAndBorrow ==
    /\ stored >= 2
    /\ stored' = stored - 2
    /\ lent' = lent + 1
    /\ atDesk' = atDesk + 1
    /\ light' = IF stored' > 0 THEN "green" ELSE "red"

\* The IT desk takes a stored laptop for an update just as a student hands a
\* faulty one in there, in one step.
RecallAndHandIn ==
    /\ stored > 0
    /\ lent > 0
    /\ stored' = stored - 1
    /\ lent' = lent - 1
    /\ atDesk' = atDesk + 2
    /\ light' = IF stored' > 0 THEN "green" ELSE "red"

\* The IT desk lends a mended laptop straight to a student without storing it.
DeskLoan ==
    /\ atDesk > 0
    /\ atDesk' = atDesk - 1
    /\ lent' = lent + 1
    /\ UNCHANGED << stored, light >>

CartSpec == Init /\ [][Next \/ CartFix]_vars

PairSpec == Init /\ [][Next \/ PairBorrow]_vars

GiveBackSpec == Init /\ [][Next \/ PairGiveBack]_vars

DoubleSpec == Init /\ [][Next \/ DoubleStore]_vars

DeskSpec == Init /\ [][Next \/ TwoFromDesk]_vars

CrowdSpec == Init /\ [][Next \/ CrowdBorrow]_vars

RecallSpec == Init /\ [][Next \/ RecallAndBorrow]_vars

HandInSpec == Init /\ [][Next \/ RecallAndHandIn]_vars

DeskLoanSpec == Init /\ [][Next \/ DeskLoan]_vars
=============================================================================
