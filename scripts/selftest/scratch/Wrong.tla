\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE Wrong ----------------------------
(* A learner-style scratch spec whose cfg claims a pass it does not get. *)
EXTENDS Naturals
VARIABLE x
vars == << x >>
Init == x = 0
Up ==
    /\ x < 5
    /\ x' = x + 1
Next == Up
Spec == Init /\ [][Next]_vars
Small == x < 3
=============================================================================
