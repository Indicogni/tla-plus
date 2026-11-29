\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCFlagMutexJam ----------------------------
(* A check on the course's prose, not a lesson model. Lesson 06-04 says of
   specs/FlagMutex.tla (attempt 2) that its deadlock is a state where both
   flags are up and both processes wait. TLC prints one deadlocked state;
   this module checks the description against every reachable state with no
   Next step. *)
EXTENDS FlagMutex

\* A reachable state from which no Next step is possible: what TLC's
\* deadlock check reports. The witness checks that one exists.
Jammed == ~ENABLED Next

\* What the prose says about every such state.
JamIsBothWaiting ==
    Jammed => \A p \in Procs : flag[p] /\ pc[p] = "wait"
=============================================================================
