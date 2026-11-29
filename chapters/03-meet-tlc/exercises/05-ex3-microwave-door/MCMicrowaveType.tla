\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCMicrowaveType ---------------------------
(* The course's own check of your TypeOK. Its spec does not run the oven:
   every combination of a door value "open", "closed" or "ajar", a heating
   value TRUE, FALSE or NotABool, and a timer from -1 to MaxTime + 1 is an
   initial state, and nothing moves. In each, TypeOK must hold exactly when
   door is "open" or "closed", heating is a Boolean, and timer is between 0
   and MaxTime. NotABool is a model value (MCMicrowaveType.cfg sets it): TLC
   reports an error when a string is compared with TRUE, but a model value
   may be compared with anything and equals only itself. Leave this file as
   it is. *)
EXTENDS Microwave, Integers

CONSTANT NotABool

\* Every combination is a start; no step changes anything.
PoolSpec ==
    /\ door \in {"open", "closed", "ajar"}
    /\ heating \in BOOLEAN \cup {NotABool}
    /\ timer \in -1..(MaxTime + 1)
    /\ [][UNCHANGED vars]_vars

TypeOKAsStated ==
    TypeOK = (door \in {"open", "closed"} /\ heating \in BOOLEAN /\ timer \in 0..MaxTime)

\* Witnesses: the pool really holds each kind of out-of-type value, each next
\* to values that are in type.
DoorAjar == door = "ajar" /\ heating = FALSE /\ timer = 0
NotHeatingValue == heating = NotABool /\ door = "closed" /\ timer = 0
TimerPastMax == timer = MaxTime + 1 /\ door = "closed" /\ heating = FALSE
=============================================================================
