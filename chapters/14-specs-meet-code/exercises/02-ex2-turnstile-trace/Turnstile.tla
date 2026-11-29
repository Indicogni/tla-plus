\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE Turnstile ------------------------------
(* A coin-operated turnstile at a ferry pier. A coin unlocks the arm; one
   person pushes through and the arm locks again. A coin dropped while the
   arm is already unlocked is kept and changes nothing. A push against a
   locked arm moves nothing, so it is not a Next step: in this spec it is a
   stuttering step. It abstracts away coin values, refunds and the motor. *)
EXTENDS Naturals

VARIABLES
    locked,     \* TRUE while the arm blocks the way
    passed      \* how many people have gone through

vars == << locked, passed >>

TypeOK ==
    /\ locked \in BOOLEAN
    /\ passed \in Nat

Init ==
    /\ locked = TRUE
    /\ passed = 0

Coin ==
    /\ locked' = FALSE
    /\ UNCHANGED passed

Pass ==
    /\ ~locked
    /\ locked' = TRUE
    /\ passed' = passed + 1

Next ==
    \/ Coin
    \/ Pass

Spec == Init /\ [][Next]_vars
=============================================================================
