\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE FerrySideBox ------------------------------
(* The solved ferry with a box whose subscript is side alone. Kept so that
   EXPLAIN.md's claim is checked: it meets the exercise's goal, and TLC's
   only objection is a warning that the subscript does not seem to contain
   cars. *)
EXTENDS Ferry

SideSpec == Init /\ [][Next]_side
=============================================================================
