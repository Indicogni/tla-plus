\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------ MODULE MCCoarseBankTransferEnd ------------------------
(* A check on the course's prose, not a lesson model. Lesson 06-05 says that
   the deadlock TLC reports for specs/MCCoarseBankTransfer.tla (the coarse
   transfers without Finished) is the end of a correct run: both transfers
   at "done" and the books balanced. This module checks that against every
   reachable state with no step of EndlessNext. *)
EXTENDS MCCoarseBankTransfer

\* A reachable state from which EndlessNext offers no step: what TLC's
\* deadlock check reports for EndlessSpec. The witness checks one exists.
Jammed == ~ENABLED EndlessNext

\* What the prose says about every such state.
JamIsTheEnd ==
    Jammed =>
        /\ \A t \in Transfers : pc[t] = "done"
        /\ Conserved
=============================================================================
