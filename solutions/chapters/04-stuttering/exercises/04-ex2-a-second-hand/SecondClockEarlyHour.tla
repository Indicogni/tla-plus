\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE SecondClockEarlyHour -------------------------
(* The solved second clock with a plausible wrong TickHour: it resets the
   second hand but forgets to wait for it, so the hour can move as soon as
   minute 59 begins. Kept so that EXPLAIN.md's claim about it is checked.
   It starts at 12:59:00, a state the solved clock reaches after 59 minutes of
   ticks, so that the early move shows in one step instead of thousands. *)
EXTENDS SecondClock

EarlyTickHour ==
    /\ min = 59
    /\ sec' = 0
    /\ min' = 0
    /\ hr' = IF hr = 12 THEN 1 ELSE hr + 1

EarlyNext ==
    \/ TickSecond
    \/ TickMinute
    \/ EarlyTickHour

EarlyInit ==
    /\ hr = 12
    /\ min = 59
    /\ sec = 0

EarlySpec == EarlyInit /\ [][EarlyNext]_vars
=============================================================================
