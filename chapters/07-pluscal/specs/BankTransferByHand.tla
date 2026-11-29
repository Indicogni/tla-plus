\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE BankTransferByHand -------------------------
(* Two transfers move money from Alice's account to Bob's, written by hand
   with a program counter, the way chapter 06 does it. Each transfer reads
   Alice's balance, writes it back minus the amount, then credits Bob. It
   abstracts away the bank, overdrafts, and every other account. *)
EXTENDS Naturals

CONSTANTS
    Transfers,  \* the transfers running at once; the cfg uses {t1, t2}:
                \* two is the smallest number that can interleave
    Start,      \* Alice's opening balance; the cfg uses 10
    Amount      \* what each transfer moves; the cfg uses 3, so both
                \* transfers fit in Start with money to spare

VARIABLES
    pc,     \* pc[t]: the next step of transfer t
    alice,  \* Alice's balance
    bob,    \* Bob's balance
    seen    \* seen[t]: the balance of Alice's account that transfer t read

vars == << pc, alice, bob, seen >>

TypeOK ==
    /\ pc \in [Transfers -> {"Read", "Debit", "Credit", "Done"}]
    /\ alice \in Nat
    /\ bob \in Nat
    /\ seen \in [Transfers -> Nat]

Init ==
    /\ pc = [t \in Transfers |-> "Read"]
    /\ alice = Start
    /\ bob = 0
    /\ seen = [t \in Transfers |-> 0]

Read(t) ==
    /\ pc[t] = "Read"
    /\ seen' = [seen EXCEPT ![t] = alice]
    /\ pc' = [pc EXCEPT ![t] = "Debit"]
    /\ UNCHANGED << alice, bob >>

Debit(t) ==
    /\ pc[t] = "Debit"
    /\ alice' = seen[t] - Amount
    /\ pc' = [pc EXCEPT ![t] = "Credit"]
    /\ UNCHANGED << bob, seen >>

Credit(t) ==
    /\ pc[t] = "Credit"
    /\ bob' = bob + Amount
    /\ pc' = [pc EXCEPT ![t] = "Done"]
    /\ UNCHANGED << alice, seen >>

Next ==
    \E t \in Transfers :
        \/ Read(t)
        \/ Debit(t)
        \/ Credit(t)

Spec == Init /\ [][Next]_vars

\* Once every transfer has finished, no money was made or lost.
MoneyConserved ==
    (\A t \in Transfers : pc[t] = "Done") => alice + bob = Start

\* A witness: both transfers ran to the end.
BothDone == \A t \in Transfers : pc[t] = "Done"
=============================================================================
