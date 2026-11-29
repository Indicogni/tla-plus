\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE FixLoop ------------------------------
(* A coding agent fixes a failing test. The model writes a patch, the test
   suite runs it, and a passing patch is merged; a failing one sends the
   loop back to the model with the test output. There is no limit on
   attempts. The model is an oracle: it may write any patch in Patches. It
   abstracts away the code, the tests and how long anything takes. *)
EXTENDS Naturals

CONSTANT Patches    \* what a patch can do when tested; the cfg uses
                    \* {"passing", "failing"}

VARIABLES
    phase,  \* "write" (the model writes a patch), "test" (the suite runs
            \* it) or "merged"
    patch   \* the last patch's outcome when tested; "none" before the first

vars == << phase, patch >>

TypeOK ==
    /\ phase \in {"write", "test", "merged"}
    /\ patch \in Patches \cup {"none"}

Init ==
    /\ phase = "write"
    /\ patch = "none"

\* The oracle: the model writes some patch; the spec does not choose which.
WritePatch ==
    /\ phase = "write"
    /\ \E p \in Patches :
          /\ patch' = p
          /\ phase' = "test"

\* The suite runs the patch. Passing merges it; failing goes back to the model.
RunTests ==
    /\ phase = "test"
    /\ phase' = IF patch = "passing" THEN "merged" ELSE "write"
    /\ UNCHANGED patch

\* After the merge nothing else happens. Stopping is the design.
Halt ==
    /\ phase = "merged"
    /\ UNCHANGED vars

Next ==
    \/ WritePatch
    \/ RunTests
    \/ Halt

Spec == Init /\ [][Next]_vars

\* Weak fairness on the whole loop: while some step is possible, a step happens.
FairSpec == Spec /\ WF_vars(Next)

\* >>> GAP g1 (core): FixSpec is FairSpec plus one fairness condition on an action: the assumption about the model you are willing to defend. Define the action here if Next does not already have it, and say in a comment why you believe the assumption.
\* The assumption is about the model's choice, so it goes on the step in
\* which the model writes a passing patch, not on the test run that merges it.
WritesPassingPatch ==
    /\ WritePatch
    /\ patch' = "passing"

\* Strong fairness: a model asked again and again cannot write a failing patch
\* forever. Weak fairness is not enough, because WritesPassingPatch is
\* disabled every time the tests run. I believe it only because each failing
\* run's output goes back into the model's context, so every call sees new
\* information; a model given the same prompt every time could fail forever,
\* and then a limit on attempts is the honest fix.
FixSpec == FairSpec /\ SF_vars(WritesPassingPatch)
\* <<< GAP g1

\* The requirement: the fix is eventually merged.
EventuallyMerged == <>(phase = "merged")

\* Witnesses: a patch really is merged, and a failing patch really sends the
\* loop back to the model.
Merged == phase = "merged"
RetriedAfterFailure == phase = "write" /\ patch = "failing"
=============================================================================
