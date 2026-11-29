\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE ClaimData -------------------------------
(* The review's claimed trace, as data: one record per step, in order. a is
   the action's name and c the car. *)
EXTENDS Sequences

CONSTANTS c1, c2    \* the two cars, as model values

\* >>> GAP g1 (core): the review's trace, one record per step, such as [a |-> "Enter", c |-> c1].
Claim ==
    << [a |-> "Enter", c |-> c1],
       [a |-> "Leave", c |-> c1],
       [a |-> "Leave", c |-> c1],
       [a |-> "Enter", c |-> c2] >>
\* <<< GAP g1
=============================================================================
