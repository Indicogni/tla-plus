\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MeetingRooms ----------------------------
(* Booking meeting rooms by time slot. Each room has a calendar, and each
   person keeps their own list of bookings; the two must always agree. It
   abstracts away meeting length, invitations, recurring meetings and
   rooms of different sizes. *)
EXTENDS Naturals, FiniteSets

CONSTANTS
    Rooms,   \* the rooms; the grader uses oak and elm, so two people can meet
             \* in the same slot in different rooms
    Slots,   \* the time slots of one day; the grader uses early, midday and
             \* late, one more than Quota, so the quota can bind
    People,  \* who can book; the grader uses p1 and p2
    Nobody,  \* a model value: the room is free in that slot
    Quota    \* the most bookings one person may hold; the grader uses 2

VARIABLES
    cal,     \* the room calendars: cal[r, t] is who has room r in slot t, or Nobody
    held     \* the personal calendars: held[p] is the set of <<room, slot>> pairs p has booked

vars == << cal, held >>

\* >>> GAP g1 (gate): what kind of value cal and held hold. cal is a function of two arguments, a room and a slot.
TypeOK ==
    /\ cal \in [Rooms \X Slots -> People \cup {Nobody}]
    /\ held \in [People -> SUBSET (Rooms \X Slots)]
\* <<< GAP g1

\* >>> GAP g2 (gate): every room is free in every slot, and nobody has booked anything.
Init ==
    /\ cal = [x \in Rooms \X Slots |-> Nobody]
    /\ held = [p \in People |-> {}]
\* <<< GAP g2

\* >>> GAP g3 (gate): person p books room r in slot t, following every rule in the README.
Book(p, r, t) ==
    /\ cal[r, t] = Nobody
    /\ \A x \in held[p] : x[2] # t
    /\ Cardinality(held[p]) < Quota
    /\ cal' = [cal EXCEPT ![r, t] = p]
    /\ held' = [held EXCEPT ![p] = @ \cup {<<r, t>>}]
\* <<< GAP g3

\* >>> GAP g4 (gate): person p cancels their own booking of room r in slot t.
Cancel(p, r, t) ==
    /\ cal[r, t] # Nobody
    /\ cal' = [cal EXCEPT ![r, t] = Nobody]
    /\ held' = [held EXCEPT ![p] = @ \ {<<r, t>>}]
\* <<< GAP g4

Next ==
    \/ \E p \in People, r \in Rooms, t \in Slots : Book(p, r, t)
    \/ \E p \in People, r \in Rooms, t \in Slots : Cancel(p, r, t)

Spec == Init /\ [][Next]_vars

\* The witness your cfg must reach: someone has used their whole quota.
QuotaUsed == \E p \in People : Cardinality(held[p]) = Quota
=============================================================================
