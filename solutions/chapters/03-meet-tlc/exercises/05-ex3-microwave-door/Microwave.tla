\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE Microwave ------------------------------
(* A microwave oven: a door, a heating element and a countdown timer. It
   abstracts away power levels, the turntable, the clock and the food. *)
EXTENDS Naturals

CONSTANT MaxTime    \* the longest time you can set, in ticks; the cfg uses 3,
                    \* enough for a run to tick, be paused with time left, and resume

VARIABLES
    door,       \* "open" or "closed"
    heating,    \* TRUE while the element is on
    timer       \* ticks of cooking left

vars == << door, heating, timer >>

\* >>> GAP g1 (stretch): door is "open" or "closed", heating is a Boolean, timer is between 0 and MaxTime.
TypeOK ==
    /\ door \in {"open", "closed"}
    /\ heating \in BOOLEAN
    /\ timer \in 0..MaxTime
\* <<< GAP g1

\* >>> GAP g2 (stretch): the door is closed, nothing is heating, and no time is set.
Init ==
    /\ door = "closed"
    /\ heating = FALSE
    /\ timer = 0
\* <<< GAP g2

\* >>> GAP g3 (stretch): opening the door cuts the power at once; any time left stays on the timer.
OpenDoor ==
    /\ door = "closed"
    /\ door' = "open"
    /\ heating' = FALSE
    /\ UNCHANGED timer
\* <<< GAP g3

\* >>> GAP g4 (stretch): closing the door changes nothing else.
CloseDoor ==
    /\ door = "open"
    /\ door' = "closed"
    /\ UNCHANGED << heating, timer >>
\* <<< GAP g4

\* >>> GAP g5 (stretch): while nothing is heating, you may set any time from 1 to MaxTime.
SetTimer ==
    /\ heating = FALSE
    /\ timer' \in 1..MaxTime
    /\ UNCHANGED << door, heating >>
\* <<< GAP g5

\* >>> GAP g6 (stretch): Start turns the element on, but only with the door closed and time left.
Start ==
    /\ heating = FALSE
    /\ door = "closed"
    /\ timer > 0
    /\ heating' = TRUE
    /\ UNCHANGED << door, timer >>
\* <<< GAP g6

\* >>> GAP g7 (stretch): while heating, each tick takes one off the timer; the tick that reaches 0 also turns the element off.
Tick ==
    /\ heating = TRUE
    /\ timer' = timer - 1
    /\ heating' = (timer' > 0)
    /\ UNCHANGED door
\* <<< GAP g7

Next ==
    \/ OpenDoor
    \/ CloseDoor
    \/ SetTimer
    \/ Start
    \/ Tick

Spec == Init /\ [][Next]_vars

\* >>> GAP g8 (stretch): the element is never on while the door is open.
DoorInterlock == heating => door = "closed"
\* <<< GAP g8

\* Witnesses, supplied. Cooking needs a set timer, a closed door and Start: the
\* real work. PausedWithTimeLeft only needs time on the timer and an open door,
\* which setting the timer and opening the door reach without any cooking, so
\* it is the weaker of the two. A state cannot say whether it came after a cook.
Cooking == heating = TRUE
PausedWithTimeLeft == door = "open" /\ timer > 0
=============================================================================
