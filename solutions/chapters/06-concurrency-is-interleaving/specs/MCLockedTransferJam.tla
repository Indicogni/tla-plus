\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCLockedTransferJam --------------------------
(* A check on the course's prose, not a lesson model. Lesson 06-05 says of
   specs/LockedTransfer.tla that its deadlock is a circle: the transfer
   paying from "a" holds the lock on "a" and waits for "b", and the other
   holds "b" and waits for "a". TLC prints one deadlocked state; this module
   checks the description against every reachable state with no Next step. *)
EXTENDS LockedTransfer

\* A reachable state from which no Next step is possible: what TLC's
\* deadlock check reports. The witness checks that one exists.
Jammed == ~ENABLED Next

\* What the prose says about every such state.
JamIsACircle ==
    Jammed =>
        \A t \in Transfers :
            /\ pc[t] = "lock2"
            /\ lock[First(t)] = t
            /\ lock[Second(t)] # t
            /\ lock[Second(t)] # 0
=============================================================================
