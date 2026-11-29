\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCShortcuts ------------------------------
(* Nine moves a teammate proposed for the bike dock, each added to your
   Next. Every one keeps every bike counted and the sign honest, so Safety
   has nothing to object to. The first eight move two bikes in one step,
   and their cfgs expect OneAtATime to be violated (some of them also take
   a route the requirement does not have; their cfgs judge only the count).
   ShedHandout moves one bike along a route the requirement does not have,
   and its cfg expects OneAtATime to hold: that route breaks "nothing else
   moves a bike", which the grader's hidden checks judge, not "one at a
   time". Do not edit this module. *)
EXTENDS BikeDockProps

\* The mechanic's trolley holds two bikes, so Repair docks two at once.
TrolleyRepair ==
    /\ shed >= 2
    /\ docked + 2 <= Slots
    /\ shed' = shed - 2
    /\ docked' = docked + 2
    /\ sign' = "bikes"
    /\ UNCHANGED riding

\* Two friends rent together: two bikes leave the dock in one step.
GroupRent ==
    /\ docked >= 2
    /\ docked' = docked - 2
    /\ riding' = riding + 2
    /\ sign' = IF docked' > 0 THEN "bikes" ELSE "empty"
    /\ UNCHANGED shed

\* Two riders come back together, one with a broken bike: one bike docks and
\* the other goes to the shed, in one step.
PairReturn ==
    /\ riding >= 2
    /\ docked < Slots
    /\ riding' = riding - 2
    /\ docked' = docked + 1
    /\ shed' = shed + 1
    /\ sign' = "bikes"

\* A rider docks a bike and the mechanic docks a mended one, in one step.
DoubleDock ==
    /\ riding > 0
    /\ shed > 0
    /\ docked + 2 <= Slots
    /\ riding' = riding - 1
    /\ shed' = shed - 1
    /\ docked' = docked + 2
    /\ sign' = "bikes"

\* The mechanic brings out two mended bikes in one step: one into a free
\* slot, the other straight to a rider.
TwoFromShed ==
    /\ shed >= 2
    /\ docked < Slots
    /\ shed' = shed - 2
    /\ docked' = docked + 1
    /\ riding' = riding + 1
    /\ sign' = "bikes"

\* Two riders arrive together: one takes a bike from a slot and the mechanic
\* hands the other a mended bike straight from the shed, in one step.
CrowdRent ==
    /\ docked > 0
    /\ shed > 0
    /\ docked' = docked - 1
    /\ shed' = shed - 1
    /\ riding' = riding + 2
    /\ sign' = IF docked' > 0 THEN "bikes" ELSE "empty"

\* The mechanic wheels a docked bike to the shed for a check just as a rider
\* takes another from its slot, in one step.
RecallAndRent ==
    /\ docked >= 2
    /\ docked' = docked - 2
    /\ riding' = riding + 1
    /\ shed' = shed + 1
    /\ sign' = IF docked' > 0 THEN "bikes" ELSE "empty"

\* The mechanic wheels a docked bike to the shed for a check just as a rider
\* leaves a broken one there, in one step.
RecallAndReport ==
    /\ docked > 0
    /\ riding > 0
    /\ docked' = docked - 1
    /\ riding' = riding - 1
    /\ shed' = shed + 2
    /\ sign' = IF docked' > 0 THEN "bikes" ELSE "empty"

\* The mechanic hands a mended bike straight to a rider without docking it.
ShedHandout ==
    /\ shed > 0
    /\ shed' = shed - 1
    /\ riding' = riding + 1
    /\ UNCHANGED << docked, sign >>

TrolleySpec == Init /\ [][Next \/ TrolleyRepair]_vars

GroupSpec == Init /\ [][Next \/ GroupRent]_vars

ReturnSpec == Init /\ [][Next \/ PairReturn]_vars

DoubleSpec == Init /\ [][Next \/ DoubleDock]_vars

ShedSpec == Init /\ [][Next \/ TwoFromShed]_vars

CrowdSpec == Init /\ [][Next \/ CrowdRent]_vars

RecallSpec == Init /\ [][Next \/ RecallAndRent]_vars

ReportSpec == Init /\ [][Next \/ RecallAndReport]_vars

HandoutSpec == Init /\ [][Next \/ ShedHandout]_vars
=============================================================================
