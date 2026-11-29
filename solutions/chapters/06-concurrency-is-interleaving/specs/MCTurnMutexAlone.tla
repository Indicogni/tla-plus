\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCTurnMutexAlone ---------------------------
(* A check on the course's prose, not a lesson model. Lesson 06-04 says that
   attempt 3 (specs/TurnMutex.tla) never reaches PetersonByHand's AloneInside
   state: one process inside, the other gone for good, and the turn naming
   the one that left. It can reach a process inside with the other gone, if
   the turn was already the stayer's; the witness checks that. *)
EXTENDS TurnMutex

\* Witness: one process inside while the other has left for good.
InsideOtherGone == \E p \in Procs : pc[p] = "inside" /\ pc[Other(p)] = "gone"

\* PetersonByHand's AloneInside, which the prose says attempt 3 never reaches.
NotAloneOffTurn ==
    ~\E p \in Procs : pc[p] = "inside" /\ pc[Other(p)] = "gone" /\ turn = Other(p)
=============================================================================
