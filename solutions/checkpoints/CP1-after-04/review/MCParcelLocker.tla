\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCParcelLocker ----------------------------
(* A check on REVIEW-ANSWER.md, not a lesson model. It runs the fixes the
   answer accepts and the ones it turns down, one spec each, against the
   reviewed cfg's properties. *)
EXTENDS ParcelLocker

\* The teammate's Take, without the door guard.
TakeAnyDoor ==
    /\ opener = "customer"
    /\ parcel = "in"
    /\ parcel' = "none"
    /\ UNCHANGED << door, opener >>

\* Accepted alternative: the keypad session ends when the door shuts.
ShutResets ==
    /\ door = "open"
    /\ door' = "closed"
    /\ opener' = "nobody"
    /\ UNCHANGED parcel

ResetSpec == Init /\ [][CourierOpens \/ Drop \/ CustomerOpens \/ TakeAnyDoor \/ ShutResets]_vars

\* Turned down: Take checks the door but no longer who opened it.
TakeAnyOpener ==
    /\ door = "open"
    /\ parcel = "in"
    /\ parcel' = "none"
    /\ UNCHANGED << door, opener >>

AnyOpenerSpec == Init /\ [][CourierOpens \/ Drop \/ CustomerOpens \/ TakeAnyOpener \/ Shut]_vars

\* Turned down: the customer may not shut the door while the parcel is in.
ShutOnlyEmpty ==
    /\ door = "open"
    /\ ~(opener = "customer" /\ parcel = "in")
    /\ door' = "closed"
    /\ UNCHANGED << parcel, opener >>

NoShutSpec == Init /\ [][CourierOpens \/ Drop \/ CustomerOpens \/ TakeAnyDoor \/ ShutOnlyEmpty]_vars

\* The state the turned-down fix rules out: a customer who opened the door
\* and shut it again, leaving the parcel inside.
WalkedAway == door = "closed" /\ opener = "customer" /\ parcel = "in"

NoWalkAway == ~WalkedAway

\* Turned down: Take removed from Next.
NoTakeSpec == Init /\ [][CourierOpens \/ Drop \/ CustomerOpens \/ Shut]_vars

NeverCollected == ~Collected
=============================================================================
