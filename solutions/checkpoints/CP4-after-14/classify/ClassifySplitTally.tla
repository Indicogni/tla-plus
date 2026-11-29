\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------- MODULE ClassifySplitTally -------------------------
(* Evidence for classify item 9, not a lesson model. Two workers each add
   one to a shared count by reading it into a local and writing the local
   plus one, with each statement under a label of its own. *)
EXTENDS Naturals

CONSTANT Workers    \* the cfg uses {w1, w2}: two is the smallest number that can interleave

(* --algorithm ClassifySplitTally
variables count = 0;

process worker \in Workers
variables tmp = 0;
begin
  Load:
    tmp := count;
  Store:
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
        /\ pc = [self \in ProcSet |-> "Load"]

Load(self) == /\ pc[self] = "Load"
              /\ tmp' = [tmp EXCEPT ![self] = count]
              /\ pc' = [pc EXCEPT ![self] = "Store"]
              /\ count' = count

Store(self) == /\ pc[self] = "Store"
               /\ count' = tmp[self] + 1
               /\ pc' = [pc EXCEPT ![self] = "Done"]
               /\ tmp' = tmp

worker(self) == Load(self) \/ Store(self)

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
