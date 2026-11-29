\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCTurnMutexJam ----------------------------
(* A check on the course's prose, not a lesson model. Lesson 06-04 says of
   specs/TurnMutex.tla (attempt 3) that in its deadlock the process holding
   the turn has left for good while the other one waits for the turn. TLC
   prints one deadlocked state; this module checks the description against
   every reachable state with no Next step. *)
EXTENDS TurnMutex

\* A reachable state from which no Next step is possible: what TLC's
\* deadlock check reports. The witness checks that one exists.
Jammed == ~ENABLED Next

\* What the prose says about every such state.
JamIsHolderGone ==
    Jammed => pc[turn] = "gone" /\ pc[Other(turn)] = "wait"
=============================================================================
