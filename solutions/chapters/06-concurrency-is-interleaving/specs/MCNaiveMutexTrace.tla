\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCNaiveMutexTrace --------------------------
(* A check on the course's prose, not a lesson model. Lesson 06-04 says of
   specs/NaiveMutex.tla (attempt 1) that in every shortest run that breaks
   MutualExclusion, both processes pass the look before either raises its
   flag. TLC breaks ties between equally short traces in its own way, so
   this module checks the description against every shortest violating run,
   not only the one TLC prints. It adds two history variables that record
   whether any look has come after any flag was raised. *)
EXTENDS NaiveMutex, TLC

VARIABLES
    raisedOnce,      \* TRUE once some Set step has raised a flag
    lookAfterRaise   \* TRUE once a Check step has come after such a Set step

HInit == Init /\ raisedOnce = FALSE /\ lookAfterRaise = FALSE

\* A Check step moves a process from "check" to "set"; a Set step from "set"
\* to "inside".
CheckStep == \E p \in Procs : pc[p] = "check" /\ pc'[p] = "set"
SetStep == \E p \in Procs : pc[p] = "set" /\ pc'[p] = "inside"

HNext ==
    /\ Next
    /\ raisedOnce' = (raisedOnce \/ SetStep)
    /\ lookAfterRaise' = (lookAfterRaise \/ (raisedOnce /\ CheckStep))

HSpec == HInit /\ [][HNext]_<< vars, raisedOnce, lookAfterRaise >>

\* A state that breaks MutualExclusion at most seven levels from the start
\* (an initial state is at level 1), so the run to it has at most six steps:
\* as short as a violating run gets in this model. The witness checks that
\* such a state exists.
ShortestBreak == ~MutualExclusion /\ TLCGet("level") <= 7

\* What the prose says: in any such run, no look came after a raised flag.
BothLookedFirst == ShortestBreak => ~lookAfterRaise
=============================================================================
