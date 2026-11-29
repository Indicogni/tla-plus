\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCTokenRing ------------------------------
(* The induction check for TokenRing: start from every typed state in which
   Inv holds, reachable or not, take one step, and check Inv again. *)
EXTENDS TokenRing

OneStepInit == TypeOK /\ Inv
=============================================================================
