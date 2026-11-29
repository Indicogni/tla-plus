\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE ClaimData -------------------------------
(* The AI review's claimed trace, written as data: one record per step, in
   order. a is the action's name and w the worker. MCClaimReal replays it on
   Counter and MCClaimAsClaimed replays it on CounterAsClaimed. *)
EXTENDS Sequences

CONSTANTS w1, w2    \* the two workers, as model values

\* >>> GAP g1 (ai): the review's trace, one record per step, such as [a |-> "Acquire", w |-> w1].
Claim ==
    << [a |-> "Acquire", w |-> w1],
       [a |-> "Read", w |-> w1],
       [a |-> "Release", w |-> w2],
       [a |-> "Acquire", w |-> w2],
       [a |-> "Read", w |-> w2],
       [a |-> "Write", w |-> w1],
       [a |-> "Write", w |-> w2] >>
\* <<< GAP g1
=============================================================================
