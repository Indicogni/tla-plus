\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE LabelPrinter ----------------------------
(* Two packers in a warehouse share one label printer. A packer claims the
   printer by writing its own name into holder, prints, and releases it.
   Claiming must wait until nobody holds the printer. It abstracts away
   what is printed and how long printing takes. *)
EXTENDS Naturals

CONSTANTS
    Packers,  \* the packers; the cfg uses {p1, p2}: two can collide
    Nobody    \* a model value: nobody holds the printer

(* --algorithm LabelPrinter
variables holder = Nobody;

process packer \in Packers
begin
\* >>> GAP g1 (warm-up): replace the TRUE: a packer may claim the printer only while nobody holds it.
  Claim:   await TRUE;                       \* GAP
\* <<< GAP g1
           holder := self;
  Print:   skip;
  Release: holder := Nobody;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, holder

vars == << pc, holder >>

ProcSet == (Packers)

Init == (* Global variables *)
        /\ holder = Nobody
        /\ pc = [self \in ProcSet |-> "Claim"]

Claim(self) == /\ pc[self] = "Claim"
               /\ TRUE
               /\ holder' = self
               /\ pc' = [pc EXCEPT ![self] = "Print"]

Print(self) == /\ pc[self] = "Print"
               /\ TRUE
               /\ pc' = [pc EXCEPT ![self] = "Release"]
               /\ UNCHANGED holder

Release(self) == /\ pc[self] = "Release"
                 /\ holder' = Nobody
                 /\ pc' = [pc EXCEPT ![self] = "Done"]

packer(self) == Claim(self) \/ Print(self) \/ Release(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Packers: packer(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ holder \in Packers \cup {Nobody}
    /\ pc \in [Packers -> {"Claim", "Print", "Release", "Done"}]

\* At most one packer is printing.
OnePrinting ==
    \A p, q \in Packers : (p # q) => ~(pc[p] = "Print" /\ pc[q] = "Print")

\* The lock tells the truth: from its claim to its release, a packer is the
\* holder.
HolderIsPrinter ==
    \A p \in Packers : pc[p] \in {"Print", "Release"} => holder = p

\* A witness: both packers printed and finished.
BothFinished == \A p \in Packers : pc[p] = "Done"
=============================================================================
