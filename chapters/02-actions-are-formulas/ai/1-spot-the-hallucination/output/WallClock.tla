\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE WallClock ------------------------------
(* A twelve-hour wall clock that shows only the hour. *)
EXTENDS Naturals

VARIABLE hour   \* 1 to 12

vars == << hour >>

Init == hour = 12

Tick ==
    /\ hour' = (hour % 12) + 1

Next == Tick

Spec == Init /\ [][Next]_vars

TypeOK == hour \in 1..12

Eleven == hour = 11
=============================================================================
