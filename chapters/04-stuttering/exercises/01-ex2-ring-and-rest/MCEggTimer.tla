\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCEggTimer ------------------------------
(* The course's checks of your Done. Two run a broken timer with your Done
   added. In the first the dial jams one tick before zero; in the second the
   dial reaches zero and the bell is broken. Neither timer rings, so each stop
   is a real bug, and TLC must still report the deadlock. A Done that lets a
   state stutter before the bell has rung would hide it. The third runs your
   own timer and checks, in every state, that Done is possible only once the
   bell has rung. Leave this file as it is. *)
EXTENDS EggTimer

\* The jammed dial: it stops moving at 1.
JammedTick ==
    /\ left > 1
    /\ left' = left - 1
    /\ UNCHANGED rung

JammedNext ==
    \/ JammedTick
    \/ Ring
    \/ Done

JammedSpec == Init /\ [][JammedNext]_vars

\* The broken bell: the dial counts down, and Ring never fires.
SilentNext ==
    \/ Tick
    \/ Done

SilentSpec == Init /\ [][SilentNext]_vars

\* Done can happen only in a state where the bell has rung.
DoneOnlyAfterBell == ENABLED Done => rung
=============================================================================
