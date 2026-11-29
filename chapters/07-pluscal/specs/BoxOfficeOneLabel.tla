\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE BoxOfficeOneLabel --------------------------
(* The box office, version A. A seller checks for a free seat, records the
   sale and prints the ticket, all in one step (one label). It abstracts
   away payment, seat numbers and the network. *)
EXTENDS Naturals

CONSTANTS
    Sellers,  \* the ticket sellers; the cfg uses {s1, s2}: two is the
              \* smallest number that can interleave
    Seats     \* seats left for sale; the cfg uses 1, so the two sellers
              \* compete for the last seat

(* --algorithm BoxOfficeOneLabel
variables sold = 0, printed = 0;

process seller \in Sellers
begin
  Check: if sold < Seats then
           sold := sold + 1;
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
                     THEN /\ sold' = sold + 1
                          /\ printed' = printed + 1
                     ELSE /\ TRUE
                          /\ UNCHANGED << sold, printed >>
               /\ pc' = [pc EXCEPT ![self] = "Done"]

seller(self) == Check(self)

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
    /\ pc \in [Sellers -> {"Check", "Done"}]

\* Never more tickets in customers' hands than seats.
NoOversell == printed <= Seats

\* The sales record matches the tickets printed.
Matched == sold = printed

\* Witnesses: the last seat was sold, and every seller has finished.
SoldOut == sold = Seats
AllDone == \A s \in Sellers : pc[s] = "Done"
=============================================================================
