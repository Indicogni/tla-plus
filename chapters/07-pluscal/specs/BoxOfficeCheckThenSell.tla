\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------- MODULE BoxOfficeCheckThenSell -----------------------
(* The box office, version B. The same statements as BoxOfficeOneLabel,
   with a second label, Sell, after the check: checking for a free seat is
   one step, and recording the sale and printing the ticket is the next. *)
EXTENDS Naturals

CONSTANTS
    Sellers,  \* the ticket sellers; the cfg uses {s1, s2}: two is the
              \* smallest number that can interleave
    Seats     \* seats left for sale; the cfg uses 1, so the two sellers
              \* compete for the last seat

(* --algorithm BoxOfficeCheckThenSell
variables sold = 0, printed = 0;

process seller \in Sellers
begin
  Check: if sold < Seats then
  Sell:    sold := sold + 1;
           printed := printed + 1;
         end if;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, sold, printed

vars == << pc, sold, printed >>

ProcSet == (Sellers)

Init == (* Global variables *)
        /\ sold = 0
        /\ printed = 0
        /\ pc = [self \in ProcSet |-> "Check"]

Check(self) == /\ pc[self] = "Check"
               /\ IF sold < Seats
                     THEN /\ pc' = [pc EXCEPT ![self] = "Sell"]
                     ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
               /\ UNCHANGED << sold, printed >>

Sell(self) == /\ pc[self] = "Sell"
              /\ sold' = sold + 1
              /\ printed' = printed + 1
              /\ pc' = [pc EXCEPT ![self] = "Done"]

seller(self) == Check(self) \/ Sell(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Sellers: seller(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ sold \in Nat
    /\ printed \in Nat
    /\ pc \in [Sellers -> {"Check", "Sell", "Done"}]

\* Never more tickets in customers' hands than seats.
NoOversell == printed <= Seats

\* The sales record matches the tickets printed.
Matched == sold = printed

\* Witnesses: the last seat was sold, and every seller has finished.
SoldOut == sold = Seats
AllDone == \A s \in Sellers : pc[s] = "Done"

\* For the interleavings lab: every variable, plus a mark that TLC computes
\* in each state for runs that end with more tickets than seats.
LabView == [sold |-> sold, printed |-> printed, pc |-> pc,
            lab_bad_Oversold |-> printed > Seats]
=============================================================================
