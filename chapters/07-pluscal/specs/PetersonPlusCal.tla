\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE PetersonPlusCal ---------------------------
(* Peterson's mutual exclusion for two processes, 0 and 1, in PlusCal. Each
   process raises its flag, gives the turn away, and waits until the other
   process is not interested or has given the turn back. It abstracts away
   what happens inside the critical section and assumes each read and write
   of a shared variable is atomic. *)
EXTENDS Naturals

(* --algorithm PetersonPlusCal
variables flag = [p \in {0, 1} |-> FALSE], turn = 0;

process proc \in {0, 1}
begin
  Want:  while TRUE do
           flag[self] := TRUE;
  Yield:   turn := 1 - self;
  Wait:    await flag[1 - self] = FALSE \/ turn = self;
  CS:      skip;
  Leave:   flag[self] := FALSE;
         end while;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, flag, turn

vars == << pc, flag, turn >>

ProcSet == ({0, 1})

Init == (* Global variables *)
        /\ flag = [p \in {0, 1} |-> FALSE]
        /\ turn = 0
        /\ pc = [self \in ProcSet |-> "Want"]

Want(self) == /\ pc[self] = "Want"
              /\ flag' = [flag EXCEPT ![self] = TRUE]
              /\ pc' = [pc EXCEPT ![self] = "Yield"]
              /\ turn' = turn

Yield(self) == /\ pc[self] = "Yield"
               /\ turn' = 1 - self
               /\ pc' = [pc EXCEPT ![self] = "Wait"]
               /\ flag' = flag

Wait(self) == /\ pc[self] = "Wait"
              /\ flag[1 - self] = FALSE \/ turn = self
              /\ pc' = [pc EXCEPT ![self] = "CS"]
              /\ UNCHANGED << flag, turn >>

CS(self) == /\ pc[self] = "CS"
            /\ TRUE
            /\ pc' = [pc EXCEPT ![self] = "Leave"]
            /\ UNCHANGED << flag, turn >>

Leave(self) == /\ pc[self] = "Leave"
               /\ flag' = [flag EXCEPT ![self] = FALSE]
               /\ pc' = [pc EXCEPT ![self] = "Want"]
               /\ turn' = turn

proc(self) == Want(self) \/ Yield(self) \/ Wait(self) \/ CS(self)
                 \/ Leave(self)

Next == (\E self \in {0, 1}: proc(self))

Spec == Init /\ [][Next]_vars

\* END TRANSLATION

TypeOK ==
    /\ flag \in [{0, 1} -> BOOLEAN]
    /\ turn \in {0, 1}
    /\ pc \in [{0, 1} -> {"Want", "Yield", "Wait", "CS", "Leave"}]

\* At most one process is in its critical section.
MutualExclusion == ~(pc[0] = "CS" /\ pc[1] = "CS")

\* Witnesses: each process gets in, and both can be waiting at once.
ZeroInCS == pc[0] = "CS"
OneInCS == pc[1] = "CS"
BothWaiting == pc[0] = "Wait" /\ pc[1] = "Wait"
=============================================================================
