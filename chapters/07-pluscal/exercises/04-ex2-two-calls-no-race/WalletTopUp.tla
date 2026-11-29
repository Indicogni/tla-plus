\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE WalletTopUp -----------------------------
(* Two top-ups move money from a gift card to an app wallet at the same
   time. As modelled, each top-up reads the card balance, writes the card
   balance back minus the amount, then credits the wallet. It abstracts
   away fees, currencies and failures. *)
EXTENDS Naturals

CONSTANTS
    TopUps,  \* the top-ups running at once; the cfg uses {u1, u2}: two can
             \* interleave
    Start,   \* the gift card's balance; the cfg uses 20
    Amount   \* each top-up's amount; the cfg uses 5, so both fit

(* --algorithm WalletTopUp
variables card = Start, wallet = 0;

process topup \in TopUps
variables seen = 0;
begin
\* >>> GAP g1 (core): the card service can subtract an amount in one call. Rewrite this so a top-up takes exactly two steps, labelled Debit and Credit, and no money is made or lost.
  Read:   seen := card;                      \* GAP
  Debit:  card := seen - Amount;             \* GAP
\* <<< GAP g1
  Credit: wallet := wallet + Amount;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, card, wallet, seen

vars == << pc, card, wallet, seen >>

ProcSet == (TopUps)

Init == (* Global variables *)
        /\ card = Start
        /\ wallet = 0
        (* Process topup *)
        /\ seen = [self \in TopUps |-> 0]
        /\ pc = [self \in ProcSet |-> "Read"]

Read(self) == /\ pc[self] = "Read"
              /\ seen' = [seen EXCEPT ![self] = card]
              /\ pc' = [pc EXCEPT ![self] = "Debit"]
              /\ UNCHANGED << card, wallet >>

Debit(self) == /\ pc[self] = "Debit"
               /\ card' = seen[self] - Amount
               /\ pc' = [pc EXCEPT ![self] = "Credit"]
               /\ UNCHANGED << wallet, seen >>

Credit(self) == /\ pc[self] = "Credit"
                /\ wallet' = wallet + Amount
                /\ pc' = [pc EXCEPT ![self] = "Done"]
                /\ UNCHANGED << card, seen >>

topup(self) == Read(self) \/ Debit(self) \/ Credit(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in TopUps: topup(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ card \in Nat
    /\ wallet \in Nat
    /\ seen \in [TopUps -> Nat]

\* Once every top-up has finished, no money was made or lost.
MoneyConserved ==
    (\A u \in TopUps : pc[u] = "Done") => card + wallet = Start

\* The task's shape: a top-up has exactly two steps, Debit and Credit.
\* WalletTopUp.twosteps.cfg checks it.
TwoSteps == pc \in [TopUps -> {"Debit", "Credit", "Done"}]

\* A witness: both top-ups finished.
BothDone == \A u \in TopUps : pc[u] = "Done"
=============================================================================
