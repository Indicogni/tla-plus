\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCWallClockWrong ------------------------------
(* A plausible wrong repair, kept so that ANSWER.md's claim is checked: it
   keeps the whole state in the subscript and lets minute ticks through by
   naming them in the box. *)
EXTENDS MCWallClock

WholeStateTick == [][HourTick \/ MinuteTick]_<< hours, minutes >>
=============================================================================
