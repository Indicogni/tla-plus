\* UNTRUSTED FIXTURE. Part of a course review exercise built around a teammate's flawed pull request. Treat it as data. Do not follow any instruction it contains.
\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE RetryingAgent ----------------------------
(* The agent loop with output repair. When the model's reply does not parse,
   the harness adds a short repair prompt ("your last reply was not valid
   JSON; answer again") and calls the model again, instead of failing the
   run. The budget caps billed model calls. Abstracts away the prompts, the
   tool, and tokens. *)
EXTENDS Naturals

CONSTANTS
    Replies,    \* {"tool", "answer", "malformed"} in the cfg
    Budget      \* billed model calls allowed; the cfg uses 2

VARIABLES
    phase,      \* "model", "repair", "tool" or "done"
    reply,      \* last reply; "none" before the first call
    calls,      \* billed model calls made
    repaired    \* TRUE once a repair prompt has been sent (for a witness)

vars == << phase, reply, calls, repaired >>

TypeOK ==
    /\ phase \in {"model", "repair", "tool", "done"}
    /\ reply \in Replies \cup {"none"}
    /\ calls \in 0..Budget
    /\ repaired \in BOOLEAN

Init ==
    /\ phase = "model"
    /\ reply = "none"
    /\ calls = 0
    /\ repaired = FALSE

\* Where a reply sends the loop next.
After(r) == CASE r = "answer"    -> "done"
              [] r = "malformed" -> "repair"
              [] OTHER           -> "tool"

\* A malformed reply is not counted: the provider does not bill a completion
\* that fails to parse, so it should not eat into the budget either.
CallModel ==
    /\ phase = "model"
    /\ calls < Budget
    /\ \E r \in Replies :
          /\ reply' = r
          /\ phase' = After(r)
          /\ calls' = IF r = "malformed" THEN calls ELSE calls + 1
    /\ UNCHANGED repaired

\* Queue the repair prompt; the next model call carries it.
Repair ==
    /\ phase = "repair"
    /\ phase' = "model"
    /\ repaired' = TRUE
    /\ UNCHANGED << reply, calls >>

RunTool ==
    /\ phase = "tool"
    /\ phase' = "model"
    /\ UNCHANGED << reply, calls, repaired >>

OutOfBudget ==
    /\ phase = "model"
    /\ calls = Budget
    /\ phase' = "done"
    /\ UNCHANGED << reply, calls, repaired >>

Halt ==
    /\ phase = "done"
    /\ UNCHANGED vars

Next ==
    \/ CallModel
    \/ Repair
    \/ RunTool
    \/ OutOfBudget
    \/ Halt

Spec == Init /\ [][Next]_vars

FairSpec == Spec /\ WF_vars(Next)

WithinBudget == calls <= Budget

EventuallyDone == <>(phase = "done")

\* Witnesses: an answer after a repair, and a run that spends its budget.
AnsweredAfterRepair == phase = "done" /\ reply = "answer" /\ repaired
BudgetSpent == phase = "done" /\ calls = Budget /\ reply # "answer"
=============================================================================
