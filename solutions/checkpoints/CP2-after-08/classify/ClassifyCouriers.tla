\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ClassifyCouriers ----------------------------
(* Evidence for classify items 1, 3, 5 and 10 of CP2. A depot hands parcels to
   couriers; each courier carries at most MaxLoad parcels at once, and a
   parcel keeps its courier once it has one. Abstracted away: routes, time,
   and what happens to a parcel after delivery. *)
EXTENDS Naturals

CONSTANTS
    Parcels,   \* model values; the cfgs use {q1, q2}
    Couriers,  \* model values; the cfgs use {c1, c2}
    None,      \* a model value: the parcel has no courier yet
    MaxLoad    \* an integer, because the spec compares loads with it;
               \* the cfgs use 2, so one courier could carry both parcels

VARIABLES
    courier,   \* the courier of each parcel, or None
    load,      \* how many undelivered parcels each courier carries
    done       \* the set of delivered parcels

vars == << courier, load, done >>

TypeOK ==
    /\ courier \in [Parcels -> Couriers \cup {None}]
    /\ load \in [Couriers -> 0..MaxLoad]
    /\ done \subseteq Parcels

Init ==
    /\ courier = [q \in Parcels |-> None]
    /\ load = [c \in Couriers |-> 0]
    /\ done = {}

\* Any courier with room may take the parcel.
Assign(q, c) ==
    /\ courier[q] = None
    /\ load[c] < MaxLoad
    /\ courier' = [courier EXCEPT ![q] = c]
    /\ load' = [load EXCEPT ![c] = @ + 1]
    /\ UNCHANGED done

\* Item 1, word for word: "a courier with room" written with CHOOSE.
AssignChosen(q) ==
    LET c == CHOOSE c \in Couriers : load[c] < MaxLoad
    IN  /\ courier[q] = None
        /\ \E d \in Couriers : load[d] < MaxLoad
        /\ courier' = [courier EXCEPT ![q] = c]
        /\ load' = [load EXCEPT ![c] = @ + 1]
        /\ UNCHANGED done

Deliver(q) ==
    /\ courier[q] # None
    /\ q \notin done
    /\ done' = done \cup {q}
    /\ load' = [load EXCEPT ![courier[q]] = @ - 1]
    /\ UNCHANGED courier

\* Every parcel delivered: nothing is left to do, and that is not a bug.
Finished ==
    /\ done = Parcels
    /\ UNCHANGED vars

Next ==
    \/ \E q \in Parcels, c \in Couriers : Assign(q, c)
    \/ \E q \in Parcels : Deliver(q)
    \/ Finished

NextChosen ==
    \/ \E q \in Parcels : AssignChosen(q)
    \/ \E q \in Parcels : Deliver(q)
    \/ Finished

Spec == Init /\ [][Next]_vars

SpecChosen == Init /\ [][NextChosen]_vars

\* Item 3, word for word: an action, because it mentions courier'.
KeepCourier == \A q \in Parcels : courier[q] # None => courier'[q] = courier[q]

\* Item 3, the way to check it: a temporal formula, for a PROPERTY line.
CourierKept == [][KeepCourier]_courier

\* Two couriers out at once, each with room for more.
SplitLoad == \A c \in Couriers : load[c] = 1

\* Item 1: asking TLC to refute "never split" is how to look for a split.
NeverSplit == ~SplitLoad

\* Witness: every parcel delivered.
AllDelivered == done = Parcels
=============================================================================
