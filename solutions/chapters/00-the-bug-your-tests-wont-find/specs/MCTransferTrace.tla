\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCTransferTrace ---------------------------
(* A check on the course's prose, not a lesson model. Lessons 00-01 to 00-04,
   HINTS.md and the 00-ai1 answer describe the shortest trace that breaks
   NoFreeMoney in words: both transfers read 100, transfer 2's debit is the
   one that is lost, transfer 2 is paid, and transfer 1 has not paid yet.
   TLC breaks ties between equally short traces in its own way, so this
   module checks the description against every shortest violating run, not
   only the one TLC happens to print. *)
EXTENDS Transfer, TLC

\* A state that breaks NoFreeMoney and is at most six levels from the start
\* (TLCGet("level") counts states, and an initial state is at level 1), so
\* the run to it has at most five steps: as short as a violating run gets in
\* this model. The witness checks that such a state exists.
ShortestBreak == ~NoFreeMoney /\ TLCGet("level") <= 6

\* What the prose says about the last state of any such run.
ShortestTraceShape ==
    ShortestBreak =>
        /\ seen[1] = Start /\ seen[2] = Start  \* both read before either debited
        /\ balance = Start - Amt1              \* transfer 1 wrote last, from its
                                               \* stale copy: transfer 2's debit is lost
        /\ paid = Amt2                         \* only transfer 2's payee is paid
        /\ pc[1] = "credit" /\ pc[2] = "done"  \* only transfer 2 has finished
=============================================================================
