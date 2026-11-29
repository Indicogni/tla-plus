\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 03 (vending machine). The engine copies this file to
   GateHidden.tla and checks it against the learner's spec. *)
EXTENDS VendingMachine

\* @lesson 03-02
PaidInFull == box >= sales * Price

\* @lesson 03-05
NothingLost == stock + sales = Stock

\* @lesson 03-05
CreditInRange == credit \in 0..Price

\* @lesson 03-03
CompletedSaleSeen == sales > 0

\* @lesson 03-03
SoldOutSeen == stock = 0

\* @lesson 03-03
RefundablePartial == credit > 0 /\ credit < Price
=============================================================================
