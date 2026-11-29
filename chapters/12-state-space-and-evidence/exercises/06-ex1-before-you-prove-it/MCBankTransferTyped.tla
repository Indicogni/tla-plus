\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCBankTransferTyped --------------------------
(* The step a proof of MoneyConserved would have to make, checked by TLC
   first: from every typed state in which StepInv holds, does every step
   keep it? A proof by induction needs an invariant that passes this. *)
EXTENDS BankTransferTyped

\* >>> GAP g1 (warm-up): the invariant a proof would carry from step to step. Keep MoneyConserved as one conjunct.
StepInv == MoneyConserved                    \* GAP
\* <<< GAP g1

\* Every typed state in which StepInv holds, reachable or not.
StepInit == TypeOK /\ StepInv
=============================================================================
