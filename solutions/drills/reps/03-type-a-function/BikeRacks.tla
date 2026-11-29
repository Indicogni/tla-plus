\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE BikeRacks ------------------------------
(* Bike racks at a station, one per platform. A rider parks on any platform's
   rack and later takes the bike away. The racks were built in a hurry: nothing
   stops a rider from leaning a bike against a full rack, and a teammate swears
   it never happens. It abstracts away which bike is whose and the trains. *)
EXTENDS Naturals

CONSTANTS
    Platforms,  \* the racks; the cfg uses {east, west}, model values
    Slots,      \* slots per rack; the cfg uses 2
    Riders      \* riders who come by bike; the cfgs use 3, one more than a rack holds

VARIABLES
    parked,     \* parked[p]: bikes at platform p's rack
    riding      \* bikes still on the road

vars == << parked, riding >>

\* >>> GAP g1 (warm-up): the type of each variable. A rack holds at most Slots bikes.
TypeOK ==
    /\ parked \in [Platforms -> 0..Slots]
    /\ riding \in 0..Riders
\* <<< GAP g1

Init ==
    /\ parked = [p \in Platforms |-> 0]
    /\ riding = Riders

\* The bug the racks were built with: there is no check for a free slot.
Park(p) ==
    /\ riding > 0
    /\ parked' = [parked EXCEPT ![p] = @ + 1]
    /\ riding' = riding - 1

Collect(p) ==
    /\ parked[p] > 0
    /\ parked' = [parked EXCEPT ![p] = @ - 1]
    /\ riding' = riding + 1

Next ==
    \/ \E p \in Platforms : Park(p)
    \/ \E p \in Platforms : Collect(p)

Spec == Init /\ [][Next]_vars

\* The racks as they should have been built: a rider parks only in a free
\* slot. BikeRacks.grader.cfg runs this spec, in which no rack can overflow.
ParkChecked(p) ==
    /\ parked[p] < Slots
    /\ Park(p)

CheckedNext ==
    \/ \E p \in Platforms : ParkChecked(p)
    \/ \E p \in Platforms : Collect(p)

CheckedSpec == Init /\ [][CheckedNext]_vars

\* Witness: one rack is full.
SomeRackFull == \E p \in Platforms : parked[p] = Slots
=============================================================================
