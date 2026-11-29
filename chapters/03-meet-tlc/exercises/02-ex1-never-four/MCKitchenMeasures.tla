\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCKitchenMeasures --------------------------
(* The course's own check of your NeverFour, in every pair of amounts. Its
   spec does not pour: every pair TypeOK allows is an initial state, and
   nothing moves. In each pair, NeverFour must be false exactly when the big
   jug holds 4 cups. A claim about another amount, or about the small jug,
   fails here. Leave this file as it is. *)
EXTENDS KitchenMeasures

\* Every pair of amounts is a start; no step changes anything.
EveryPairSpec == TypeOK /\ [][UNCHANGED vars]_vars

ClaimIsAboutFour == NeverFour = (big # 4)

\* Witness: the pool really holds a pair with 4 cups in the big jug.
FourCups == big = 4
=============================================================================
