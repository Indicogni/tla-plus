\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE LabelRoll ------------------------------
(* Two packing stations print shipping labels from one shared roll. Each
   station loops: while the roll has labels left, it prints one, and the
   whole loop body is one step. It abstracts away paper jams and what is
   printed on a label. *)
EXTENDS Naturals

CONSTANTS
    Stations,  \* the packing stations; the cfg uses {s1, s2}: two can
               \* interleave
    RollSize   \* labels on a new roll; the cfg uses 3, odd, so the two
               \* stations cannot print the same number of labels each

(* --algorithm LabelRoll
variables roll = RollSize, printed = 0;

process station \in Stations
begin
\* >>> GAP g1 (warm-up): the translator stops here. Give this statement the label it needs, named Print.
  Print: while roll > 0 do
\* <<< GAP g1
           roll := roll - 1;
           printed := printed + 1;
         end while;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, roll, printed

vars == << pc, roll, printed >>

ProcSet == (Stations)

Init == (* Global variables *)
        /\ roll = RollSize
        /\ printed = 0
        /\ pc = [self \in ProcSet |-> "Print"]

Print(self) == /\ pc[self] = "Print"
               /\ IF roll > 0
                     THEN /\ roll' = roll - 1
                          /\ printed' = printed + 1
                          /\ pc' = [pc EXCEPT ![self] = "Print"]
                     ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
                          /\ UNCHANGED << roll, printed >>

station(self) == Print(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Stations: station(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ roll \in 0..RollSize
    /\ printed \in 0..RollSize

\* Every label is either still on the roll or printed.
Accounted == roll + printed = RollSize

\* A witness: the roll ran out.
RollEmpty == roll = 0
=============================================================================
