\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE ClassifyHalfFrame ---------------------------
(* Evidence for classify item 10 of CP1: an action that says what happens
   to x and nothing about y. *)
EXTENDS Naturals

VARIABLES x, y

vars == << x, y >>

Init ==
    /\ x = 0
    /\ y = 0

\* Item 10, word for word: y' is not mentioned.
Bump ==
    /\ x < 2
    /\ x' = x + 1

Next == Bump

Spec == Init /\ [][Next]_vars
=============================================================================
