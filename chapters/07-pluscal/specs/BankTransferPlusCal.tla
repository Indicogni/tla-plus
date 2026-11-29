\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE BankTransferPlusCal -------------------------
(* The same two transfers as BankTransferByHand, written in PlusCal. The
   translator writes the program counter, the frame and Next for us; its
   output is the block of TLA+ below the algorithm. *)
EXTENDS Naturals

CONSTANTS
    Transfers,  \* the transfers running at once; the cfg uses {t1, t2}:
                \* two is the smallest number that can interleave
    Start,      \* Alice's opening balance; the cfg uses 10
    Amount      \* what each transfer moves; the cfg uses 3, so both
                \* transfers fit in Start with money to spare

(* --algorithm BankTransferPlusCal
variables alice = Start, bob = 0;

process transfer \in Transfers
variables seen = 0;
begin
  Read:   seen := alice;
  Debit:  alice := seen - Amount;
  Credit: bob := bob + Amount;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, alice, bob, seen

vars == << pc, alice, bob, seen >>

ProcSet == (Transfers)

Init == (* Global variables *)
        /\ alice = Start
        /\ bob = 0
        (* Process transfer *)
        /\ seen = [self \in Transfers |-> 0]
        /\ pc = [self \in ProcSet |-> "Read"]

Read(self) == /\ pc[self] = "Read"
              /\ seen' = [seen EXCEPT ![self] = alice]
              /\ pc' = [pc EXCEPT ![self] = "Debit"]
              /\ UNCHANGED << alice, bob >>

Debit(self) == /\ pc[self] = "Debit"
               /\ alice' = seen[self] - Amount
               /\ pc' = [pc EXCEPT ![self] = "Credit"]
               /\ UNCHANGED << bob, seen >>

Credit(self) == /\ pc[self] = "Credit"
                /\ bob' = bob + Amount
                /\ pc' = [pc EXCEPT ![self] = "Done"]
                /\ UNCHANGED << alice, seen >>

transfer(self) == Read(self) \/ Debit(self) \/ Credit(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Transfers: transfer(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ pc \in [Transfers -> {"Read", "Debit", "Credit", "Done"}]
    /\ alice \in Nat
    /\ bob \in Nat
    /\ seen \in [Transfers -> Nat]

\* Once every transfer has finished, no money was made or lost.
MoneyConserved ==
    (\A t \in Transfers : pc[t] = "Done") => alice + bob = Start

\* A witness: both transfers ran to the end.
BothDone == \A t \in Transfers : pc[t] = "Done"
=============================================================================
