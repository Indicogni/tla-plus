\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCBankTransferTyped --------------------------
(* The step a proof of MoneyConserved would have to make, checked by TLC
   first: from every typed state in which StepInv holds, does every step
   keep it? A proof by induction needs an invariant that passes this. *)
EXTENDS BankTransferTyped

\* >>> GAP g1 (warm-up): the invariant a proof would carry from step to step. Keep MoneyConserved as one conjunct.
\* MoneyConserved alone allows a state with money in flight and no payee.
\* The next debit overwrites inFlight and the total changes. Saying that
\* nothing is in flight without a payee closes that gap.
StepInv ==
    /\ MoneyConserved
    /\ payee = "none" => inFlight = 0
\* <<< GAP g1

\* Every typed state in which StepInv holds, reachable or not.
StepInit == TypeOK /\ StepInv
=============================================================================
