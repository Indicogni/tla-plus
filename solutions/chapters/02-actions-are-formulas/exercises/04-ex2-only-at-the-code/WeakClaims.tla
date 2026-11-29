\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE WeakClaims ------------------------------
(* Two wrong answers to 02-04-ex2, checked against the course's worn locks.
   Kept to check the claims in EXPLAIN.md. Not answers. *)
EXTENDS MCDialLock

\* Checks two wheels and forgets the third.
TwoWheels == open => (a = 2 /\ b = 0)

\* Uses "or" where the requirement needs "and".
AnyWheel == open => (a = 2 \/ b = 0 \/ c = 1)
=============================================================================
