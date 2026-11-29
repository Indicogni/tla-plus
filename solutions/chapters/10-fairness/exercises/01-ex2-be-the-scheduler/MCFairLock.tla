\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE MCFairLock ------------------------------
(* You are the scheduler, and you are hostile. Write your strategy as an
   action: in each state it says which steps you allow. TLC then checks two
   things about the behaviors your strategy produces. They must be legal
   behaviors of FairLock even when the system may never stop (WFNextSpec), and
   in all of them process B must wait for ever. *)
EXTENDS FairLock

\* >>> GAP g1 (core): your strategy. Allow only FairLock steps, never stop while a step is possible, and keep B waiting for ever.
HostileNext ==
    \/ /\ pc[B] = "idle"
       /\ Request(B)
    \/ /\ pc[B] = "waiting"
       /\ \/ Request(A)
          \/ Acquire(A)
          \/ Release(A)
\* <<< GAP g1

\* Your strategy, run as fast as it can: it never stops while it allows a step.
HostileSpec == Init /\ [][HostileNext]_vars /\ WF_vars(HostileNext)

\* What you are trying to achieve: from some point on, B waits for ever.
\* <>[] is read "eventually always".
BStarves == <>[](pc[B] = "waiting")
=============================================================================
