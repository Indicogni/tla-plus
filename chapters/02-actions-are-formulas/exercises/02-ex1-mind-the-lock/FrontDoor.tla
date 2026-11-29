\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE FrontDoor ------------------------------
(* A front door with a deadbolt. The bolt can be thrown only while the door
   is shut, and the door opens only with the bolt drawn. It abstracts away
   keys, who is at the door, and the frame the bolt slides into. *)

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
\* >>> GAP g1 (warm-up): say what Open does to the bolt: nothing.
    /\ TRUE                 \* GAP
\* <<< GAP g1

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
