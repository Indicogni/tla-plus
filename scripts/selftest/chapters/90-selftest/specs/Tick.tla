\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE Tick ----------------------------
(* A two-step PlusCal loop, so the engine's translation path is exercised. *)
EXTENDS Naturals

(* --algorithm Tick
variables n = 0;
begin
  Step: while n < 2 do
          n := n + 1;
        end while;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, n

vars == << pc, n >>

Init == (* Global variables *)
        /\ n = 0
        /\ pc = "Step"

Step == /\ pc = "Step"
        /\ IF n < 2
              THEN /\ n' = n + 1
                   /\ pc' = "Step"
              ELSE /\ pc' = "Done"
                   /\ n' = n

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == pc = "Done" /\ UNCHANGED vars

Next == Step
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(pc = "Done")

\* END TRANSLATION

Bounded == n <= 2

Finished == pc = "Done"
=============================================================================
