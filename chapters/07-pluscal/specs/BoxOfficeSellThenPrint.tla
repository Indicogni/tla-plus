\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------- MODULE BoxOfficeSellThenPrint -----------------------
(* The box office, version C. The same statements as BoxOfficeOneLabel,
   with a second label, Print, before the printing: checking for a free
   seat and recording the sale are one step, and printing is the next. *)
EXTENDS Naturals

CONSTANTS
    Sellers,  \* the ticket sellers; the cfg uses {s1, s2}: two is the
              \* smallest number that can interleave
    Seats     \* seats left for sale; the cfg uses 1, so the two sellers
              \* compete for the last seat

(* --algorithm BoxOfficeSellThenPrint
variables sold = 0, printed = 0;

process seller \in Sellers
begin
  Check: if sold < Seats then
           sold := sold + 1;
  Print:   printed := printed + 1;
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
                          /\ pc' = [pc EXCEPT ![self] = "Print"]
                     ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
                          /\ sold' = sold
               /\ UNCHANGED printed

Print(self) == /\ pc[self] = "Print"
               /\ printed' = printed + 1
               /\ pc' = [pc EXCEPT ![self] = "Done"]
               /\ sold' = sold

seller(self) == Check(self) \/ Print(self)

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
    /\ pc \in [Sellers -> {"Check", "Print", "Done"}]

\* Never more tickets in customers' hands than seats.
NoOversell == printed <= Seats

\* The sales record matches the tickets printed.
Matched == sold = printed

\* Two claims that allow a seller to be between its two steps: a ticket is
\* printed only for a recorded sale, and the two match when no seller is
\* about to print.
PrintedWithinSold == printed <= sold
MatchedAtRest == (\A s \in Sellers : pc[s] # "Print") => sold = printed

\* Witnesses: the last seat was sold, and every seller has finished.
SoldOut == sold = Seats
AllDone == \A s \in Sellers : pc[s] = "Done"
=============================================================================
