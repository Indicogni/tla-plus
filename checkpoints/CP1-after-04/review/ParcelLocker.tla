\* UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE ParcelLocker -----------------------------
(* One door of a parcel locker. A courier opens it, drops a parcel in and
   shuts it; later the customer opens it with their code, takes the parcel
   and shuts it. Abstracted away: the code itself (a customer who reaches
   the keypad types the right one), notifications, timeouts, and the other
   doors in the bank. *)
EXTENDS Naturals

VARIABLES
    door,   \* "closed" or "open"
    parcel, \* "none" or "in": is a parcel inside?
    opener  \* who opened the door last: "nobody", "courier" or "customer"

vars == << door, parcel, opener >>

TypeOK ==
    /\ door \in {"closed", "open"}
    /\ parcel \in {"none", "in"}
    /\ opener \in {"nobody", "courier", "customer"}

Init ==
    /\ door = "closed"
    /\ parcel = "none"
    /\ opener = "nobody"

\* The courier's app opens an empty locker.
CourierOpens ==
    /\ door = "closed"
    /\ parcel = "none"
    /\ door' = "open"
    /\ opener' = "courier"
    /\ UNCHANGED parcel

\* The courier puts the parcel in.
Drop ==
    /\ door = "open"
    /\ opener = "courier"
    /\ parcel = "none"
    /\ parcel' = "in"
    /\ UNCHANGED << door, opener >>

\* The customer types their code at a locker that holds their parcel.
CustomerOpens ==
    /\ door = "closed"
    /\ parcel = "in"
    /\ door' = "open"
    /\ opener' = "customer"
    /\ UNCHANGED parcel

\* The customer takes the parcel out.
Take ==
    /\ opener = "customer"
    /\ parcel = "in"
    /\ parcel' = "none"
    /\ UNCHANGED << door, opener >>

\* Whoever opened the door shuts it.
Shut ==
    /\ door = "open"
    /\ door' = "closed"
    /\ UNCHANGED << parcel, opener >>

Next ==
    \/ CourierOpens
    \/ Drop
    \/ CustomerOpens
    \/ Take
    \/ Shut

Spec == Init /\ [][Next]_vars

\* The locker's one promise: a parcel goes in or comes out only while the
\* door is open. Every step that changes parcel starts with the door open.
ThroughTheDoor == [][door = "open"]_parcel

\* Only the customer takes a parcel out: every step that empties the locker
\* happens after the customer opened it.
OnlyCustomerTakes == [][parcel' = "none" => opener = "customer"]_parcel

\* Witness: a customer really collects a parcel.
Collected == opener = "customer" /\ parcel = "none"
=============================================================================
