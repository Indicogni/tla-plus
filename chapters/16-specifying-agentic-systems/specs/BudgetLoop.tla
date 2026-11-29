\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE BudgetLoop -----------------------------
(* The oracle loop with a budget: at most Budget model calls, then the
   harness stops the loop whatever the model would have said. It abstracts
   away tokens and money: one call costs one unit. *)
EXTENDS Naturals

CONSTANTS
    Replies,    \* what a model call can return; the cfg uses {"tool", "answer"}
    Budget      \* model calls allowed; the cfg uses 3. Two already allow all
                \* three endings (answer at once, answer after the tool, run
                \* out of budget); three adds an answer after two tool runs

VARIABLES
    phase,  \* "model", "tool" or "done"
    reply,  \* the model's last reply; "none" before the first call
    calls   \* model calls made so far

vars == << phase, reply, calls >>

TypeOK ==
    /\ phase \in {"model", "tool", "done"}
    /\ reply \in Replies \cup {"none"}
    /\ calls \in 0..Budget

Init ==
    /\ phase = "model"
    /\ reply = "none"
    /\ calls = 0

\* The oracle, as before, but only while budget is left.
CallModel ==
    /\ phase = "model"
    /\ calls < Budget
    /\ calls' = calls + 1
    /\ \E r \in Replies :
          /\ reply' = r
          /\ phase' = IF r = "answer" THEN "done" ELSE "tool"

RunTool ==
    /\ phase = "tool"
    /\ phase' = "model"
    /\ UNCHANGED << reply, calls >>

\* The budget check. The harness stops the loop; the model is not asked.
OutOfBudget ==
    /\ phase = "model"
    /\ calls = Budget
    /\ phase' = "done"
    /\ UNCHANGED << reply, calls >>

Halt ==
    /\ phase = "done"
    /\ UNCHANGED vars

Next ==
    \/ CallModel
    \/ RunTool
    \/ OutOfBudget
    \/ Halt

Spec == Init /\ [][Next]_vars

\* Weak fairness on the loop only. Nothing is assumed about which reply the
\* model gives; each call, to the model or the tool, is assumed to return.
FairSpec == Spec /\ WF_vars(Next)

WithinBudget == calls <= Budget

EventuallyDone == <>(phase = "done")

\* Witnesses: an answer, and a run that spends the whole budget.
Answered == phase = "done" /\ reply = "answer"
BudgetSpent == phase = "done" /\ calls = Budget /\ reply = "tool"
=============================================================================
