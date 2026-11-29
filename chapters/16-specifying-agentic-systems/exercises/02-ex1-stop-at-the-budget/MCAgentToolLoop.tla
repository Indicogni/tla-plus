\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
-------------------------- MODULE MCAgentToolLoop --------------------------
(* The course's check of the OutOfBudget you write. The loop may end in two
   ways: the model answers, which costs a model call, or the harness stops it.
   StopsOnlyAtBudget says the harness stops the loop only from the model
   phase, only with the budget spent, and without touching anything but the
   phase. Leave this file as it is. *)
EXTENDS AgentToolLoop

StopsOnlyAtBudget ==
    [][ (phase # "done" /\ phase' = "done" /\ calls' = calls)
          => /\ phase = "model"
             /\ calls = Budget
             /\ UNCHANGED << pending, grant, audit >> ]_vars
=============================================================================
