\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE LastCroissant ----------------------------
(* Two baristas sell croissants from one display case. To stop them both
   selling the last one, the till software has a lock around the sale. A
   barista glances at the case, takes the lock, sells if the case looked
   non-empty, and releases the lock. Abstracted away: payment, customers,
   and every pastry but one kind. *)
EXTENDS Integers

CONSTANTS
    Baristas,  \* the baristas, as model values; the cfg uses {b1, b2}
    Stock      \* croissants in the case at opening; the cfg uses 1, the
               \* fewest for which two sales are one too many

(* --algorithm LastCroissant
variables
    stock = Stock,    \* croissants in the case
    sold = 0,         \* croissants sold so far, by either barista
    locked = FALSE;   \* the till's lock

process barista \in Baristas
variables saw = 0;    \* how many croissants this barista saw in the case
begin
  Look:   saw := stock;
  Lock:   await ~locked;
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
              /\ pc' = [pc EXCEPT ![self] = "Lock"]
              /\ UNCHANGED << stock, sold, locked >>

Lock(self) == /\ pc[self] = "Lock"
              /\ ~locked
              /\ locked' = TRUE
              /\ pc' = [pc EXCEPT ![self] = "Sell"]
              /\ UNCHANGED << stock, sold, saw >>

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

barista(self) == Look(self) \/ Lock(self) \/ Sell(self) \/ Unlock(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Baristas: barista(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ stock \in Int
    /\ sold \in Nat
    /\ locked \in BOOLEAN
    /\ saw \in [Baristas -> Int]
    /\ pc \in [Baristas -> {"Look", "Lock", "Sell", "Unlock", "Done"}]

\* The owner's rule: never sell more croissants than the case held.
NeverOversold == sold <= Stock
=============================================================================
