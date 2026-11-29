\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for the gate 03 twin (parking meter). The engine copies this
   file to GateHidden.tla and checks it against the learner's spec. *)
EXTENDS ParkingMeter

\* @lesson 03-02
PaidInFull == cashbox >= tickets * Fee

\* @lesson 03-05
NothingLost == paper + tickets = Paper

\* @lesson 03-05
PaymentInRange == paid \in 0..Fee

\* Every step moves coins in one of the three ways the requirement allows: one
\* coin into the payment, the whole payment back to the driver, or the whole
\* payment into the cash box. A cancel that keeps some coins, or a PrintTicket
\* that leaves the payment in place, breaks it; no state invariant can see the
\* second, because it reaches the same states as the reference.
\* @lesson 02-01
CoinSteps ==
    [][ \/ paid' = paid + 1 /\ cashbox' = cashbox
        \/ paid' = 0 /\ cashbox' = cashbox
        \/ paid' = 0 /\ cashbox' = cashbox + paid ]_vars

\* Each coin action works whenever the requirement says it can. A guard that
\* is too narrow, such as a cancel only when the payment is full, or a second
\* coin refused once the roll is empty, still reaches a state of every kind
\* the witnesses look for and moves coins only as CoinSteps allows; only
\* ENABLED sees the missing step.
\* @lesson 02-03
FeedWhileRoom ==
    paid < Fee =>
        ENABLED (FeedCoin /\ paid' = paid + 1 /\ UNCHANGED << cashbox, tickets, paper >>)

\* @lesson 02-03
CancelWheneverPaid ==
    paid > 0 =>
        ENABLED (Cancel /\ paid' = 0 /\ UNCHANGED << cashbox, tickets, paper >>)

\* The learner's Safety, read with other constants and values. Only the
\* number of coins in the cash box and the number of tickets differ between
\* the points below; the payment is empty and the roll matches the tickets.
Learner(f, c, t) == INSTANCE ParkingMeterProps
    WITH Fee <- f, Paper <- Paper, paid <- 0, cashbox <- c, tickets <- t, paper <- Paper - t

\* Safety must follow Fee, not the number the cfg gives it. For the current
\* number of tickets: if Safety calls a cash box one coin short unsafe, and a
\* full one safe, at Fee, it must judge the same boxes the same way at Fee + 1.
\* A placeholder Safety that is always TRUE passes here; step 6 catches it.
\* @lesson 03-01
SafetyFollowsFee ==
    tickets > 0 =>
        /\ ~Learner(Fee, Fee * tickets - 1, tickets)!Safety
               => ~Learner(Fee + 1, (Fee + 1) * tickets - 1, tickets)!Safety
        /\ Learner(Fee, Fee * tickets, tickets)!Safety
               => Learner(Fee + 1, (Fee + 1) * tickets, tickets)!Safety

\* @lesson 03-03
TicketSeen == tickets > 0

\* @lesson 03-03
RollEmptySeen == paper = 0

\* @lesson 03-03
CancellablePartial == paid > 0 /\ paid < Fee
=============================================================================
