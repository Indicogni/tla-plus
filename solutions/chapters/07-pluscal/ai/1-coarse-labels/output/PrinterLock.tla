\* UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE PrinterLock -----------------------------
(* Two print workers share one printer, guarded by the shared flag busy.

   Model of the four-step protocol:
   - Acquire: wait until the printer is free, then take it (steps 1-2).
   - Print: use the printer (step 3).
   - Release: free the printer and start over (step 4).

   MutualExclusion states that at most one worker prints at a time. *)
EXTENDS Naturals

CONSTANT Workers    \* the print workers; two are enough to contend

(* --algorithm PrinterLock
variables busy = FALSE;

process worker \in Workers
begin
  Check:   while TRUE do
             await busy = FALSE;
  Take:      busy := TRUE;
  Print:     skip;
  Release:   busy := FALSE;
           end while;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, busy

vars == << pc, busy >>

ProcSet == (Workers)

Init == (* Global variables *)
        /\ busy = FALSE
        /\ pc = [self \in ProcSet |-> "Check"]

Check(self) == /\ pc[self] = "Check"
               /\ busy = FALSE
               /\ pc' = [pc EXCEPT ![self] = "Take"]
               /\ busy' = busy

Take(self) == /\ pc[self] = "Take"
              /\ busy' = TRUE
              /\ pc' = [pc EXCEPT ![self] = "Print"]

Print(self) == /\ pc[self] = "Print"
               /\ TRUE
               /\ pc' = [pc EXCEPT ![self] = "Release"]
               /\ busy' = busy

Release(self) == /\ pc[self] = "Release"
                 /\ busy' = FALSE
                 /\ pc' = [pc EXCEPT ![self] = "Check"]

worker(self) == Check(self) \/ Take(self) \/ Print(self) \/ Release(self)

Next == (\E self \in Workers: worker(self))

Spec == Init /\ [][Next]_vars

\* END TRANSLATION

TypeOK == busy \in BOOLEAN

MutualExclusion ==
    \A v, w \in Workers : (v # w) => ~(pc[v] = "Print" /\ pc[w] = "Print")

Printing == \E w \in Workers : pc[w] = "Print"
=============================================================================
