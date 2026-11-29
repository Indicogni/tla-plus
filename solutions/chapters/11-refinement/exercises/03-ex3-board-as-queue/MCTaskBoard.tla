\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCTaskBoard -----------------------------
(* The refinement check: TaskBoard implements Queue. The board has no queue
   variable, so the mapping computes one. *)
EXTENDS TaskBoard

\* >>> GAP g1 (stretch): the waiting tasks, in posting order, and who holds what.
Q == INSTANCE Queue WITH
        q <- SelectSeq(log, LAMBDA t : status[t] = "open"),
        holding <- holder
\* <<< GAP g1

QInit == Q!Init
QStep == [][Q!Next]_Q!vars

\* Witnesses on the shadow, used by the course's MCTaskBoard.grader.cfg: two
\* tasks wait in the abstract queue at once, and two are held at once.
ShadowTwoWaiting == Q!TwoWaiting
ShadowTwoHeld == Q!TwoHeld
=============================================================================
