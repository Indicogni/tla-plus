\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------- MODULE GiftCard -------------------------------
(* A gift card used at two tills at once. Each till checks the balance,
   then debits the price: two steps, with the other till free to run in
   between. It abstracts away amounts other than the price, refunds, and
   the network between the tills and the card service. *)
EXTENDS Integers

CONSTANTS
    Tills,      \* the cfgs use {t1, t2}: two tills are enough to race
    Balance     \* the card's starting balance, in prices; the cfgs use 1

VARIABLES
    balance,    \* what is left on the card, in prices
    pc          \* pc[t]: "idle", "checked" or "done"

vars == << balance, pc >>

TypeOK ==
    /\ balance \in -Balance..Balance
    /\ pc \in [Tills -> {"idle", "checked", "done"}]

Init ==
    /\ balance = Balance
    /\ pc = [t \in Tills |-> "idle"]

\* Till t sees enough on the card for one purchase.
Check(t) ==
    /\ pc[t] = "idle"
    /\ balance >= 1
    /\ pc' = [pc EXCEPT ![t] = "checked"]
    /\ UNCHANGED balance

\* Till t debits the price.
Debit(t) ==
    /\ pc[t] = "checked"
    /\ balance' = balance - 1
    /\ pc' = [pc EXCEPT ![t] = "done"]

\* A till that found too little gives up.
Decline(t) ==
    /\ pc[t] = "idle"
    /\ balance < 1
    /\ pc' = [pc EXCEPT ![t] = "done"]
    /\ UNCHANGED balance

\* Every till has finished.
AllDone ==
    /\ \A t \in Tills : pc[t] = "done"
    /\ UNCHANGED vars

Next ==
    \/ \E t \in Tills : Check(t)
    \/ \E t \in Tills : Debit(t)
    \/ \E t \in Tills : Decline(t)
    \/ AllDone

Spec == Init /\ [][Next]_vars

\* Witness: the card has been used up.
Spent == balance = 0
=============================================================================
