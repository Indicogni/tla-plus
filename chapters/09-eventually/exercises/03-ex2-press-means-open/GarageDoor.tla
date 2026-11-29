\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE GarageDoor -----------------------------
(* A garage door with a remote. Pressing the remote while the door is shut
   starts the motor; the door opens, stays open for a while and closes by
   itself. It abstracts away the safety beam, the light and real time. *)
EXTENDS Naturals

VARIABLES
    door,       \* "closed", "opening" or "open"
    pressed     \* TRUE from a press until the motor starts

vars == << door, pressed >>

TypeOK ==
    /\ door \in {"closed", "opening", "open"}
    /\ pressed \in BOOLEAN

Init ==
    /\ door = "closed"
    /\ pressed = FALSE

Press ==
    /\ door = "closed"
    /\ ~pressed
    /\ pressed' = TRUE
    /\ UNCHANGED door

StartMotor ==
    /\ pressed
    /\ door' = "opening"
    /\ pressed' = FALSE

Opened ==
    /\ door = "opening"
    /\ door' = "open"
    /\ UNCHANGED pressed

AutoClose ==
    /\ door = "open"
    /\ door' = "closed"
    /\ UNCHANGED pressed

Next ==
    \/ Press
    \/ StartMotor
    \/ Opened
    \/ AutoClose

Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

\* The requirement: "every press of the remote opens the door".
\* The teammate's version below passes in GarageDoor.live.cfg. It also passes
\* on a door whose motor stalls (MCGarageDoor.jammed.cfg).
\* >>> GAP g1 (core): every press of the remote is followed, sooner or later, by an open door.
OpensWhenPressed == pressed => <>(door = "open")    \* GAP
\* <<< GAP g1

\* Witness: the door is opening, which needs a press and the motor.
Opening == door = "opening"
=============================================================================
