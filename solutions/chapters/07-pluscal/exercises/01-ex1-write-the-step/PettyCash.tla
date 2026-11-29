\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE PettyCash ------------------------------
(* The petty-cash clerks of PettyCashByHand, in PlusCal. Your algorithm must
   take exactly the steps the hand-written spec takes. *)
EXTENDS Naturals

CONSTANTS
    Clerks,  \* the clerks; the cfg uses {c1, c2}: two can interleave
    Start,   \* cash in the tin at the start; the cfg uses 10
    Bill     \* each clerk's bill; the cfg uses 4, so both bills fit

(* --algorithm PettyCash
variables cash = Start, paid = 0;

process clerk \in Clerks
variables seen = 0;
begin
  Count: seen := cash;
\* >>> GAP g1 (warm-up): the Pay step of PettyCashByHand: take the bill out of the cash the clerk counted, and write the payment in the book.
  Pay:   cash := seen - Bill;
         paid := paid + 1;
\* <<< GAP g1
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, cash, paid, seen

vars == << pc, cash, paid, seen >>

ProcSet == (Clerks)

Init == (* Global variables *)
        /\ cash = Start
        /\ paid = 0
        (* Process clerk *)
        /\ seen = [self \in Clerks |-> 0]
        /\ pc = [self \in ProcSet |-> "Count"]

Count(self) == /\ pc[self] = "Count"
               /\ seen' = [seen EXCEPT ![self] = cash]
               /\ pc' = [pc EXCEPT ![self] = "Pay"]
               /\ UNCHANGED << cash, paid >>

Pay(self) == /\ pc[self] = "Pay"
             /\ cash' = seen[self] - Bill
             /\ paid' = paid + 1
             /\ pc' = [pc EXCEPT ![self] = "Done"]
             /\ seen' = seen

clerk(self) == Count(self) \/ Pay(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Clerks: clerk(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ cash \in Nat
    /\ paid \in Nat
    /\ seen \in [Clerks -> Nat]

\* A witness: both clerks have paid.
BothPaid == paid = 2

\* The course's check. Leave it as it is. Hand is the hand-written spec, over
\* the same variables. StepsMatchHand says: every step your algorithm takes
\* is a step that PettyCashByHand allows (or changes nothing at all).
Hand == INSTANCE PettyCashByHand
StepsMatchHand == [][Hand!Next]_vars
=============================================================================
