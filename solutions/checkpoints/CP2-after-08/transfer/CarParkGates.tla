\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE CarParkGates ------------------------------
(* Evidence for transfer probe 2 of CP2. A car park keeps its count of free
   spaces in a database. Each entry gate lets one car in with two calls:
   read the count, then write back what it read less one. Each call is its
   own label. Abstracted away: exits, barriers, payment, and a full car
   park. *)
EXTENDS Integers

CONSTANTS
    Gates,  \* the entry gates, as model values; the cfg uses {g1, g2}, so
            \* one gate can run between the other's two calls
    Free    \* free spaces at the start; the cfg uses the probe's 10, and
            \* every check is written in terms of Free

(* --algorithm CarParkGates
variables
    free = Free;      \* the count of free spaces, as the database holds it

process gate \in Gates
variables seen = 0;   \* the count this gate read
begin
  Check:  seen := free;
  Enter:  free := seen - 1;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, free, seen

vars == << pc, free, seen >>

ProcSet == (Gates)

Init == (* Global variables *)
        /\ free = Free
        (* Process gate *)
        /\ seen = [self \in Gates |-> 0]
        /\ pc = [self \in ProcSet |-> "Check"]

Check(self) == /\ pc[self] = "Check"
               /\ seen' = [seen EXCEPT ![self] = free]
               /\ pc' = [pc EXCEPT ![self] = "Enter"]
               /\ free' = free

Enter(self) == /\ pc[self] = "Enter"
               /\ free' = seen[self] - 1
               /\ pc' = [pc EXCEPT ![self] = "Done"]
               /\ seen' = seen

gate(self) == Check(self) \/ Enter(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Gates: gate(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ free \in Int
    /\ seen \in [Gates -> Int]
    /\ pc \in [Gates -> {"Check", "Enter", "Done"}]

BothDone == \A g \in Gates : pc[g] = "Done"

\* Once both gates are done, one or two entries have been subtracted.
EndsInRange == BothDone => free \in {Free - 2, Free - 1}

\* Witness: both entries counted.
EndsAtTwoLess == BothDone /\ free = Free - 2

\* Witness: one entry lost.
EndsAtOneLess == BothDone /\ free = Free - 1
=============================================================================
