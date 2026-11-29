\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE BankTransferCapped --------------------------
(* BankTransferPlusCal with one change: Bob's account is a prepaid card
   that holds at most Cap, so a credit waits until it fits. Cap leaves room
   for one transfer's Amount, not two, so the second credit waits for
   ever. *)
EXTENDS Naturals

CONSTANTS
    Transfers,  \* the transfers running at once; the cfg uses {t1, t2}
    Start,      \* Alice's opening balance; the cfg uses 10
    Amount,     \* what each transfer moves; the cfg uses 3
    Cap         \* the most Bob's card may hold; the cfg uses 5, room for
                \* one Amount and not for two

(* --algorithm BankTransferCapped
variables alice = Start, bob = 0;

process transfer \in Transfers
variables seen = 0;
begin
  Read:   seen := alice;
  Debit:  alice := seen - Amount;
  Credit: await bob + Amount <= Cap;
          bob := bob + Amount;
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
                /\ bob + Amount <= Cap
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
    /\ bob \in 0..Cap
    /\ seen \in [Transfers -> Nat]

\* A witness: both transfers ran to the end. Here it is never reached.
BothDone == \A t \in Transfers : pc[t] = "Done"
=============================================================================
