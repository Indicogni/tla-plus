\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE LiftDoor -------------------------------
(* A lift (elevator) car serving floors 1 to Floors, with one door.

   Design notes:
   - The car departs only with the door closed.
   - While moving it may go up or down one floor at a time.
   - It stops at a floor, and the door may then open for passengers.

   Safety is captured by TypeOK, which constrains every variable to its
   valid range, so any reachable state is a valid state. *)
EXTENDS Naturals

CONSTANT Floors     \* number of floors served; 3 is enough to move both ways

VARIABLES
    floor,  \* the floor the car is at
    door,   \* "open" or "closed"
    moving  \* TRUE while the car travels

vars == << floor, door, moving >>

\* Safety invariant: every variable stays in its valid range.
TypeOK ==
    /\ floor \in 1..Floors
    /\ door \in {"open", "closed"}
    /\ moving \in BOOLEAN

Init ==
    /\ floor = 1
    /\ door = "closed"
    /\ moving = FALSE

Depart ==
    /\ ~moving
    /\ door = "closed"
    /\ moving' = TRUE
    /\ UNCHANGED << floor, door >>

GoUp ==
    /\ moving
    /\ floor < Floors
    /\ floor' = floor + 1
    /\ UNCHANGED << door, moving >>

GoDown ==
    /\ moving
    /\ floor > 1
    /\ floor' = floor - 1
    /\ UNCHANGED << door, moving >>

Stop ==
    /\ moving
    /\ moving' = FALSE
    /\ UNCHANGED << floor, door >>

OpenDoor ==
    /\ door = "closed"
    /\ door' = "open"
    /\ UNCHANGED << floor, moving >>

CloseDoor ==
    /\ door = "open"
    /\ door' = "closed"
    /\ UNCHANGED << floor, moving >>

Next ==
    \/ Depart
    \/ GoUp
    \/ GoDown
    \/ Stop
    \/ OpenDoor
    \/ CloseDoor

Spec == Init /\ [][Next]_vars

\* Helper predicates for documentation.
AtTop == floor = Floors
DoorOpen == door = "open"

\* Added in review: the claim the message makes, written down.
DoorSafe == moving => door = "closed"
=============================================================================
