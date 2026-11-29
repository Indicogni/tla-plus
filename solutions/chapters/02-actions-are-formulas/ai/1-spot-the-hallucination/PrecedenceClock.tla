\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE PrecedenceClock ----------------------------
(* WallClock without the parentheses around hour % 12. Course-written, not AI
   output. Kept to check the claim in ANSWER.md that SANY rejects the
   expression: TLA+ gives % and + overlapping precedence ranges. *)
EXTENDS Naturals

VARIABLE hour   \* 1 to 12

vars == << hour >>

Init == hour = 12

Tick ==
    /\ hour' = hour % 12 + 1

Next == Tick

Spec == Init /\ [][Next]_vars

TypeOK == hour \in 1..12
=============================================================================
