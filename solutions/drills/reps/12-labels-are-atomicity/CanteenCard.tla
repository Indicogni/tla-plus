\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE CanteenCard -----------------------------
(* One prepaid canteen card shared by a team, used at several tills at once.
   Each till runs the code in README.md: it reads the balance, and if the
   balance covers the price it asks the database to subtract the price. It
   abstracts away the menu, refunds and the card reader. *)
EXTENDS Integers

CONSTANTS
    Tills,  \* the tills; the cfgs use {left, right} or {left}
    Credit, \* the balance at the start; the cfgs use 3, enough for one meal,
            \* or 1, not enough for any
    Price   \* the price of a meal; the cfgs use 2, more than half the credit

(* --algorithm CanteenCard
variables balance = Credit;

process till \in Tills
begin
\* >>> GAP g1 (core): label the steps the way the code in README.md runs them.
  Buy:
    if balance >= Price then
  Pay:
      balance := balance - Price;
    end if;
\* <<< GAP g1
end process;
end algorithm; *)
\* BEGIN TRANSLATION (chksum(pcal) = "e5d5850b" /\ chksum(tla) = "856b3172")
VARIABLES pc, balance

vars == << pc, balance >>

ProcSet == (Tills)

Init == (* Global variables *)
        /\ balance = Credit
        /\ pc = [self \in ProcSet |-> "Buy"]

Buy(self) == /\ pc[self] = "Buy"
             /\ IF balance >= Price
                   THEN /\ pc' = [pc EXCEPT ![self] = "Pay"]
                   ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
             /\ UNCHANGED balance

Pay(self) == /\ pc[self] = "Pay"
             /\ balance' = balance - Price
             /\ pc' = [pc EXCEPT ![self] = "Done"]

till(self) == Buy(self) \/ Pay(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Tills: till(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION 

TypeOK ==
    /\ pc \in [Tills -> STRING]
    /\ balance \in Int

\* The card never goes below zero.
NeverOverdrawn == balance >= 0

\* Witness: a meal was paid for.
MealPaid == balance = Credit - Price

\* Witness: every till has finished and the card was not charged.
Declined == (\A t \in Tills : pc[t] = "Done") /\ balance = Credit
=============================================================================
