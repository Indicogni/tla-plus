\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ClassifyTally ----------------------------
(* Evidence for classify item 9, not a lesson model. Two workers each add
   one to a shared count by reading it into a local and writing the local
   plus one, with both statements under one label. *)
EXTENDS Naturals

CONSTANT Workers    \* the cfg uses {w1, w2}: two is the smallest number that can interleave

(* --algorithm ClassifyTally
variables count = 0;

process worker \in Workers
variables tmp = 0;
begin
  Bump:
    tmp := count;
    count := tmp + 1;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, count, tmp

vars == << pc, count, tmp >>

ProcSet == (Workers)

Init == (* Global variables *)
        /\ count = 0
        (* Process worker *)
        /\ tmp = [self \in Workers |-> 0]
        /\ pc = [self \in ProcSet |-> "Bump"]

Bump(self) == /\ pc[self] = "Bump"
              /\ tmp' = [tmp EXCEPT ![self] = count]
              /\ count' = tmp'[self] + 1
              /\ pc' = [pc EXCEPT ![self] = "Done"]

worker(self) == Bump(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Workers: worker(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

\* Once both workers are done, both additions are in the count.
NoLostAdd == (\A w \in Workers : pc[w] = "Done") => count = 2

\* Witness: both workers finished.
BothDone == \A w \in Workers : pc[w] = "Done"
=============================================================================
