\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE Countdown ------------------------------
(* The abstract timer: a number of seconds left that goes down by one until it
   reaches zero, and does get there. This file is the contract: leave it as
   it is. *)
EXTENDS Naturals

CONSTANTS
    Start   \* seconds on the timer at the start; the cfg uses 12

VARIABLES
    left    \* seconds left

Init == left = Start

Tick ==
    /\ left > 0
    /\ left' = left - 1

Spec == Init /\ [][Tick]_left /\ WF_left(Tick)
=============================================================================
