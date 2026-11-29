\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE PrinterLock -----------------------------
(* The course's repair of the printer protocol. The platform has no atomic
   test-and-set, so one shared flag cannot work: two workers can both read
   it as FALSE before either writes it. This version uses Peterson's
   algorithm instead: one flag per worker and a shared turn, with every
   write of shared memory in its own label. The wait at Check reads want
   and turn in one step, which the model treats as atomic. It needs
   exactly two workers.

   TLC found no violation in a model where each shared read and write is
   atomic and seen in program order. Real processors and compilers reorder
   memory operations, so in C this needs sequentially consistent atomics or
   fences. In practice, use the platform's mutex if it has one. *)
EXTENDS Naturals, FiniteSets

CONSTANT Workers    \* the print workers; exactly two, as Peterson requires

ASSUME Cardinality(Workers) = 2

\* The other worker.
Other(w) == CHOOSE v \in Workers : v # w

(* --algorithm PrinterLock
variables want = [w \in Workers |-> FALSE], turn = CHOOSE w \in Workers : TRUE;

process worker \in Workers
begin
  Raise:   while TRUE do
             want[self] := TRUE;
  Yield:     turn := Other(self);
  Check:     await want[Other(self)] = FALSE \/ turn = self;
  Print:     skip;
  Release:   want[self] := FALSE;
           end while;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, want, turn

vars == << pc, want, turn >>

ProcSet == (Workers)

Init == (* Global variables *)
        /\ want = [w \in Workers |-> FALSE]
        /\ turn = (CHOOSE w \in Workers : TRUE)
        /\ pc = [self \in ProcSet |-> "Raise"]

Raise(self) == /\ pc[self] = "Raise"
               /\ want' = [want EXCEPT ![self] = TRUE]
               /\ pc' = [pc EXCEPT ![self] = "Yield"]
               /\ turn' = turn

Yield(self) == /\ pc[self] = "Yield"
               /\ turn' = Other(self)
               /\ pc' = [pc EXCEPT ![self] = "Check"]
               /\ want' = want

Check(self) == /\ pc[self] = "Check"
               /\ want[Other(self)] = FALSE \/ turn = self
               /\ pc' = [pc EXCEPT ![self] = "Print"]
               /\ UNCHANGED << want, turn >>

Print(self) == /\ pc[self] = "Print"
               /\ TRUE
               /\ pc' = [pc EXCEPT ![self] = "Release"]
               /\ UNCHANGED << want, turn >>

Release(self) == /\ pc[self] = "Release"
                 /\ want' = [want EXCEPT ![self] = FALSE]
                 /\ pc' = [pc EXCEPT ![self] = "Raise"]
                 /\ turn' = turn

worker(self) == Raise(self) \/ Yield(self) \/ Check(self) \/ Print(self)
                   \/ Release(self)

Next == (\E self \in Workers: worker(self))

Spec == Init /\ [][Next]_vars

\* END TRANSLATION

TypeOK ==
    /\ want \in [Workers -> BOOLEAN]
    /\ turn \in Workers

MutualExclusion ==
    \A v, w \in Workers : (v # w) => ~(pc[v] = "Print" /\ pc[w] = "Print")

\* Witnesses: a worker prints, and both want the printer at once.
Printing == \E w \in Workers : pc[w] = "Print"
BothWaiting == \A w \in Workers : pc[w] = "Check"
=============================================================================
