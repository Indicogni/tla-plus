\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE Narrow ----------------------------
(* Two boxes for `@subscript: all`: Spec leaves y out of its subscript,
   WideSpec has every variable. TLC finds no violation in either. *)
EXTENDS Naturals
VARIABLES x, y
vars == << x, y >>
Init == x = 0 /\ y = 0
Up ==
    /\ x < 2
    /\ x' = x + 1
    /\ y' = y
Next == Up
Spec == Init /\ [][Next]_x
WideSpec == Init /\ [][Next]_vars
Bounded == x <= 2
AtTwo == x = 2
=============================================================================
