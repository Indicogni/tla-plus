\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE AmPmClock -------------------------------
(* An hour clock with a small window that shows "am" or "pm". It starts at
   midnight. The window changes when the hour hand goes from 11 to 12. It
   abstracts away minutes and how long an hour takes. *)
EXTENDS Naturals

VARIABLES
    hr,     \* the hour the hand points at, 1 to 12
    half    \* the window: "am" or "pm"

vars == << hr, half >>

TypeOK ==
    /\ hr \in 1..12
    /\ half \in {"am", "pm"}

Init ==
    /\ hr = 12
    /\ half = "am"

\* >>> GAP g1 (warm-up): the window changes only when the hand goes from 11 to 12. Every other hour it stays as it is.
Advance ==
    /\ hr' = IF hr = 12 THEN 1 ELSE hr + 1
    /\ half' = IF hr = 11
                THEN (IF half = "am" THEN "pm" ELSE "am")
                ELSE half
\* <<< GAP g1

Next ==
    \/ Advance

Spec == Init /\ [][Next]_vars

\* Witness: the last hour of the day. Reaching it takes a whole day.
ElevenPm == hr = 11 /\ half = "pm"

\* ---------------------------------------------------------------------------
\* The course's checks. Leave them as they are.

\* The hour hand alone is a valid hour clock (its step half; both start at 12).
Hour == INSTANCE HourClock
HourSteps == [][Hour!Next]_hr

\* The window changes only on the step from 11 to 12.
HalfRule == [][hr = 11 /\ hr' = 12]_half

\* And on that step it does change: at noon and at midnight alike.
HalfFlips == [][hr = 11 => half' # half]_hr
=============================================================================
