\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE LooseDoor ------------------------------
(* FrontDoor with Open's frame replaced by what the logic allows when Open
   does not mention the bolt: any value, here limited to the two values TypeOK
   allows, so that TLC can run it. Kept to check the claim that BoltedShut
   would fail right after the first Open. *)

VARIABLES
    door,   \* "open" or "shut"
    bolt    \* "thrown" or "drawn"

vars == << door, bolt >>

TypeOK ==
    /\ door \in {"open", "shut"}
    /\ bolt \in {"thrown", "drawn"}

Init ==
    /\ door = "shut"
    /\ bolt = "drawn"

\* Open the door. This needs the bolt drawn, and does nothing to the bolt.
Open ==
    /\ door = "shut"
    /\ bolt = "drawn"
    /\ door' = "open"
    /\ bolt' \in {"thrown", "drawn"}

Close ==
    /\ door = "open"
    /\ door' = "shut"
    /\ UNCHANGED bolt

Bolt ==
    /\ door = "shut"
    /\ bolt = "drawn"
    /\ bolt' = "thrown"
    /\ UNCHANGED door

Unbolt ==
    /\ bolt = "thrown"
    /\ bolt' = "drawn"
    /\ UNCHANGED door

Next ==
    \/ Open
    \/ Close
    \/ Bolt
    \/ Unbolt

Spec == Init /\ [][Next]_vars

\* The requirement: whenever the bolt is thrown, the door is shut.
BoltedShut == bolt = "thrown" => door = "shut"

\* Witness: the door gets opened.
DoorOpen == door = "open"
=============================================================================
