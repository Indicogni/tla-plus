\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCSpinLock ------------------------------
(* The induction check for SpinLock: start from every typed state in which
   Inv holds, reachable or not, take one step, and check Inv again. *)
EXTENDS SpinLock

OneStepInit == TypeOK /\ Inv
=============================================================================
