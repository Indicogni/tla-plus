\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE LastCroissantJoined -------------------------
(* A second answer to question 3 of trace task 1: the Lock label deleted, so
   the glance and the taking of the lock are one step, enabled only while
   the lock is free. Abstracted away: as in LastCroissant. *)
EXTENDS Integers

CONSTANTS
    Baristas,  \* the cfg uses {b1, b2}, as for LastCroissant
    Stock      \* the cfg uses 1, as for LastCroissant

(* --algorithm LastCroissantJoined
variables
    stock = Stock,
    sold = 0,
    locked = FALSE;

process barista \in Baristas
variables saw = 0;
begin
  Look:   saw := stock;
          await ~locked;
          locked := TRUE;
  Sell:   if saw > 0 then
            stock := stock - 1;
            sold := sold + 1;
          end if;
  Unlock: locked := FALSE;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, stock, sold, locked, saw

vars == << pc, stock, sold, locked, saw >>

ProcSet == (Baristas)

Init == (* Global variables *)
        /\ stock = Stock
        /\ sold = 0
        /\ locked = FALSE
        (* Process barista *)
        /\ saw = [self \in Baristas |-> 0]
        /\ pc = [self \in ProcSet |-> "Look"]

Look(self) == /\ pc[self] = "Look"
              /\ saw' = [saw EXCEPT ![self] = stock]
              /\ ~locked
              /\ locked' = TRUE
              /\ pc' = [pc EXCEPT ![self] = "Sell"]
              /\ UNCHANGED << stock, sold >>

Sell(self) == /\ pc[self] = "Sell"
              /\ IF saw[self] > 0
                    THEN /\ stock' = stock - 1
                         /\ sold' = sold + 1
                    ELSE /\ TRUE
                         /\ UNCHANGED << stock, sold >>
              /\ pc' = [pc EXCEPT ![self] = "Unlock"]
              /\ UNCHANGED << locked, saw >>

Unlock(self) == /\ pc[self] = "Unlock"
                /\ locked' = FALSE
                /\ pc' = [pc EXCEPT ![self] = "Done"]
                /\ UNCHANGED << stock, sold, saw >>

barista(self) == Look(self) \/ Sell(self) \/ Unlock(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Baristas: barista(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

NeverOversold == sold <= Stock

\* Witness: both baristas are done and the case is empty.
SoldOut == stock = 0 /\ \A b \in Baristas : pc[b] = "Done"
=============================================================================
