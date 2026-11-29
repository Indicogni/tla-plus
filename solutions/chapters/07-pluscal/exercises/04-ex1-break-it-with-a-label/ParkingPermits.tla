\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ParkingPermits ----------------------------
(* A parking office has a few spaces left. Two clerks hand out permits: a
   clerk checks the register for a free space, records the issue, and
   hands a permit over the counter. As written, all of that is one step.
   It abstracts away cars, fees and expiry. *)
EXTENDS Naturals

CONSTANTS
    Clerks,  \* the clerks; the cfg uses {c1, c2}: two can interleave
    Spaces   \* spaces left; the cfg uses 1, so the clerks compete for it

(* --algorithm ParkingPermits
variables issued = 0, permits = 0;

process clerk \in Clerks
begin
  Check:   if issued < Spaces then
\* >>> GAP g1 (warm-up): add one label, named Issue, so that two clerks can both hand out a permit for the last space.
  Issue:     issued := issued + 1;
\* <<< GAP g1
             permits := permits + 1;
           end if;
end process;
end algorithm; *)
\* BEGIN TRANSLATION
VARIABLES pc, issued, permits

vars == << pc, issued, permits >>

ProcSet == (Clerks)

Init == (* Global variables *)
        /\ issued = 0
        /\ permits = 0
        /\ pc = [self \in ProcSet |-> "Check"]

Check(self) == /\ pc[self] = "Check"
               /\ IF issued < Spaces
                     THEN /\ pc' = [pc EXCEPT ![self] = "Issue"]
                     ELSE /\ pc' = [pc EXCEPT ![self] = "Done"]
               /\ UNCHANGED << issued, permits >>

Issue(self) == /\ pc[self] = "Issue"
               /\ issued' = issued + 1
               /\ permits' = permits + 1
               /\ pc' = [pc EXCEPT ![self] = "Done"]

clerk(self) == Check(self) \/ Issue(self)

(* Allow infinite stuttering to prevent deadlock on termination. *)
Terminating == /\ \A self \in ProcSet: pc[self] = "Done"
               /\ UNCHANGED vars

Next == (\E self \in Clerks: clerk(self))
           \/ Terminating

Spec == Init /\ [][Next]_vars

Termination == <>(\A self \in ProcSet: pc[self] = "Done")

\* END TRANSLATION

TypeOK ==
    /\ issued \in Nat
    /\ permits \in Nat

\* Never more permits over the counter than spaces.
NoOverIssue == permits <= Spaces

\* A witness: the last space was issued.
Full == issued = Spaces
=============================================================================
