\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCGarageDoor ----------------------------
(* The course's own checks of OpensWhenPressed, on two doors.

   The jammed door's motor is too weak: you press the remote, the motor
   starts, the door lifts a little, stalls, and drops back shut. It never
   opens, so your OpensWhenPressed must fail here. It fails only if it
   insists on an open door: a door that merely starts to move, or a press
   that is merely used up, is what this door does.

   The idle door is the real door in a house where nobody has to press the
   remote: the motor, the door and the timer never stall, but a press may
   never come. Every press still opens the door, so your OpensWhenPressed
   must pass here. A formula that demands an open door again and again,
   pressed or not, fails here.

   Leave this file as it is. *)
EXTENDS GarageDoor

\* The door lifts a little and drops back shut.
Stall ==
    /\ door = "opening"
    /\ door' = "closed"
    /\ UNCHANGED pressed

JammedNext ==
    \/ Press
    \/ StartMotor
    \/ Stall

JammedSpec == Init /\ [][JammedNext]_vars /\ WF_vars(JammedNext)

\* The real door, with no promise that anyone presses the remote.
IdleSpec ==
    /\ Init /\ [][Next]_vars
    /\ WF_vars(StartMotor) /\ WF_vars(Opened) /\ WF_vars(AutoClose)
=============================================================================
