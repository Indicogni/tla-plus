\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
---------------------------- MODULE ResearchLoop ----------------------------
(* A research assistant's loop: ask the model, run a web search when it asks
   for one, and stop on an answer or when the budget runs out. The model is
   an oracle. It abstracts away the question, the search results and tokens. *)
EXTENDS Naturals

CONSTANTS
    Replies,    \* what a model call can return; the cfg uses {"search", "answer"}
    Budget      \* model calls allowed; the cfg uses 3, enough for an answer
                \* after one search and for a run that never answers

VARIABLES
    phase,  \* "model", "search" or "done"
    reply,  \* the model's last reply; "none" before the first call
    calls   \* model calls made so far

vars == << phase, reply, calls >>

TypeOK ==
    /\ phase \in {"model", "search", "done"}
    /\ reply \in Replies \cup {"none"}
    /\ calls \in 0..Budget

Init ==
    /\ phase = "model"
    /\ reply = "none"
    /\ calls = 0

\* >>> GAP g1 (warm-up): the model may return any reply in Replies. "answer" ends the loop; any other reply runs the search.
CallModel ==
    /\ phase = "model"
    /\ calls < Budget
    /\ calls' = calls + 1
    /\ \E r \in Replies :
          /\ reply' = r
          /\ phase' = IF r = "answer" THEN "done" ELSE "search"
\* <<< GAP g1

RunSearch ==
    /\ phase = "search"
    /\ phase' = "model"
    /\ UNCHANGED << reply, calls >>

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
    \/ RunSearch
    \/ OutOfBudget
    \/ Halt

Spec == Init /\ [][Next]_vars

WithinBudget == calls <= Budget

\* An answer ends the loop: the loop never searches, or asks again, after one.
AnswerStops == reply = "answer" => phase = "done"

\* Witnesses: an answer after at least one search, and a run that never answers.
AnsweredAfterSearch == phase = "done" /\ reply = "answer" /\ calls > 1
BudgetSpent == phase = "done" /\ calls = Budget /\ reply # "answer"
=============================================================================
