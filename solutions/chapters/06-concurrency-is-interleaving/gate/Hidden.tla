\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE GateHidden ------------------------------
(* Hidden checks for gate 06 (ticket sellers). The engine copies this file to
   GateHidden.tla and checks it against the learner's spec. *)
EXTENDS TicketSellers

\* @lesson 06-02
HiddenTypes ==
    /\ left \in 0..Tickets
    /\ sold \in 0..Tickets
    /\ locked \in BOOLEAN
    /\ pc \in [Sellers -> {"idle", "check", "sell", "release"}]

\* @lesson 06-01
NoOversell == sold <= Tickets

\* @lesson 06-03
TicketsConserved == left + sold = Tickets

\* @lesson 06-04
OneAtTheCounter ==
    \A s, t \in Sellers : (pc[s] # "idle" /\ pc[t] # "idle") => s = t

\* @lesson 06-02
LockMatchesPc == locked = (\E s \in Sellers : pc[s] # "idle")

\* @lesson 06-01
SoldOutSeen == left = 0 /\ sold = Tickets

\* @lesson 06-05
CheckedAfterSoldOut == left = 0 /\ \E s \in Sellers : pc[s] = "check"

\* @lesson 06-04
OtherWaits == \E s, t \in Sellers : s # t /\ pc[s] = "sell" /\ pc[t] = "idle" /\ locked
=============================================================================
