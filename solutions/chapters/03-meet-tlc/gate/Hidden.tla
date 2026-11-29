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

\* Every step moves coins in one of the three ways the requirement allows: one
\* coin into the credit, the whole credit back to the customer, or the whole
\* credit into the box. A refund that keeps some coins, or a Dispense that
\* leaves the credit in place, breaks it; no state invariant can see the
\* second, because it reaches the same states as the reference.
\* @lesson 02-01
CoinSteps ==
    [][ \/ credit' = credit + 1 /\ box' = box
        \/ credit' = 0 /\ box' = box
        \/ credit' = 0 /\ box' = box + credit ]_vars

\* Each coin action works whenever the requirement says it can. A guard that
\* is too narrow, such as a refund only when the credit is full, or a second
\* coin refused once the machine is sold out, still reaches a state of every
\* kind the witnesses look for and moves coins only as CoinSteps allows; only
\* ENABLED sees the missing step.
\* @lesson 02-03
InsertWhileRoom ==
    credit < Price =>
        ENABLED (InsertCoin /\ credit' = credit + 1 /\ UNCHANGED << box, sales, stock >>)

\* @lesson 02-03
RefundWheneverCredit ==
    credit > 0 =>
        ENABLED (Refund /\ credit' = 0 /\ UNCHANGED << box, sales, stock >>)

\* The learner's Safety, read with other constants and values. Only the
\* number of coins in the box and the number of sales differ between the
\* points below; the credit is empty and the stock matches the sales.
Learner(p, b, s) == INSTANCE VendingMachineProps
    WITH Price <- p, Stock <- Stock, credit <- 0, box <- b, sales <- s, stock <- Stock - s

\* Safety must follow Price, not the number the cfg gives it. For the current
\* number of sales: if Safety calls a box one coin short unsafe, and a full
\* box safe, at Price, it must judge the same boxes the same way at Price + 1.
\* A placeholder Safety that is always TRUE passes here; step 6 catches it.
\* @lesson 03-01
SafetyFollowsPrice ==
    sales > 0 =>
        /\ ~Learner(Price, Price * sales - 1, sales)!Safety
               => ~Learner(Price + 1, (Price + 1) * sales - 1, sales)!Safety
        /\ Learner(Price, Price * sales, sales)!Safety
               => Learner(Price + 1, (Price + 1) * sales, sales)!Safety

\* @lesson 03-03
CompletedSaleSeen == sales > 0

\* @lesson 03-03
SoldOutSeen == stock = 0

\* @lesson 03-03
RefundablePartial == credit > 0 /\ credit < Price
=============================================================================
