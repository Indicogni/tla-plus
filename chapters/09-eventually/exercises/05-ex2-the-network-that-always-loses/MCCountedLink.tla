\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE MCCountedLink ----------------------------
(* The course's second check of your Lose. It runs your link with one more
   variable, fired, which counts every Lose step from outside. Your losses
   counter must agree with it in every state: each loss adds exactly one.
   A Lose that does not count, or jumps straight to the bound, breaks
   LossesCounted. The state constraint keeps the model finite even when
   Lose has no bound. Leave this file as it is. *)
EXTENDS FlakyLink

VARIABLE fired  \* Lose steps taken so far, counted by the course

countedVars == << inflight, delivered, losses, fired >>

CountedInit ==
    /\ Init
    /\ fired = 0

CountedLose ==
    /\ Lose
    /\ fired' = fired + 1

CountedOther ==
    /\ (Send \/ Deliver \/ Finished)
    /\ UNCHANGED fired

CountedNext ==
    \/ CountedLose
    \/ CountedOther

CountedSpec == CountedInit /\ [][CountedNext]_countedVars /\ WF_countedVars(CountedNext)

LossesCounted == losses = fired

FiredBound == fired <= MaxLosses + 1
=============================================================================
