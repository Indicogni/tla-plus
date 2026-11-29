\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE Tally -------------------------------
(* A counter that only goes up by one: the spec impl/tally.py is checked
   against by the validate self-test. *)
EXTENDS Naturals

VARIABLE n

vars == << n >>

Init == n = 0

Add == n' = n + 1

Next == Add

Spec == Init /\ [][Next]_vars
=============================================================================
