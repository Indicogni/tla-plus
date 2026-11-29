\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE RideDispatch ----------------------------
(* Ride dispatch for a small taxi firm. Riders wait for a pickup; a free
   driver's app shows a waiting rider, the driver taps accept, drives over
   and drops the rider off, after which the rider may book again.
   Abstracted away: maps, prices, timeouts, and the network between the
   apps and the dispatch server (calls to the server do not fail). *)
EXTENDS Naturals

CONSTANTS
    Drivers,   \* the drivers, as model values
    Riders,    \* the riders, as model values
    NoDriver,  \* a model value: the rider has no driver yet
    NoRider    \* a model value: the driver's app shows no rider

VARIABLES
    assigned,  \* the dispatch server's record: the driver of each rider, or NoDriver
    stage,     \* each driver's app: "idle", "offered" or "driving"
    shown      \* the rider each driver's app is showing, or NoRider

vars == << assigned, stage, shown >>

TypeOK ==
    /\ assigned \in [Riders -> Drivers \cup {NoDriver}]
    /\ stage \in [Drivers -> {"idle", "offered", "driving"}]
    /\ shown \in [Drivers -> Riders \cup {NoRider}]

Init ==
    /\ assigned = [r \in Riders |-> NoDriver]
    /\ stage = [d \in Drivers |-> "idle"]
    /\ shown = [d \in Drivers |-> NoRider]

\* A free driver's app asks the server for a waiting rider and shows it.
See(d, r) ==
    /\ stage[d] = "idle"
    /\ assigned[r] = NoDriver
    /\ shown' = [shown EXCEPT ![d] = r]
    /\ stage' = [stage EXCEPT ![d] = "offered"]
    /\ UNCHANGED assigned

\* The driver taps accept; the server records the driver for that rider,
\* if the rider still has none. The check and the write are one step: the
\* server does them in one transaction.
Accept(d) ==
    /\ stage[d] = "offered"
    /\ assigned[shown[d]] = NoDriver
    /\ assigned' = [assigned EXCEPT ![shown[d]] = d]
    /\ stage' = [stage EXCEPT ![d] = "driving"]
    /\ UNCHANGED shown

\* Another driver accepted first: the server refuses, and the app goes back
\* to idle.
Missed(d) ==
    /\ stage[d] = "offered"
    /\ assigned[shown[d]] # NoDriver
    /\ stage' = [stage EXCEPT ![d] = "idle"]
    /\ shown' = [shown EXCEPT ![d] = NoRider]
    /\ UNCHANGED assigned

\* The driver drops the rider off; the rider can book again.
DropOff(d) ==
    /\ stage[d] = "driving"
    /\ assigned' = [assigned EXCEPT ![shown[d]] = NoDriver]
    /\ stage' = [stage EXCEPT ![d] = "idle"]
    /\ shown' = [shown EXCEPT ![d] = NoRider]

Next ==
    \/ \E d \in Drivers, r \in Riders : See(d, r)
    \/ \E d \in Drivers : Accept(d)
    \/ \E d \in Drivers : Missed(d)
    \/ \E d \in Drivers : DropOff(d)

Spec == Init /\ [][Next]_vars

\* The firm's promise to riders: two drivers never head for the same rider.
OneDriverPerRider ==
    \A d, e \in Drivers :
        (d # e /\ stage[d] = "driving" /\ stage[e] = "driving") => shown[d] # shown[e]

\* Witness: a driver is on the way to a rider.
OnTheWay == \E d \in Drivers : stage[d] = "driving"

\* Witness: every driver is on the way to a rider at the same time.
AllOnTheWay == \A d \in Drivers : stage[d] = "driving"
=============================================================================
