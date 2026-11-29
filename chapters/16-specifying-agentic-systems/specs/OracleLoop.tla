\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE OracleLoop -----------------------------
(* An agent loop with no budget. The language model is an oracle: a call can
   return any reply in Replies, and nothing in the spec says which one. It
   abstracts away prompts, tokens, latency, and what the tool does. *)
EXTENDS Naturals

CONSTANT Replies    \* what a model call can return; the cfg uses
                    \* {"tool", "answer"}: one reply keeps the loop going and
                    \* one ends it, which is all the shape this needs

VARIABLES
    phase,  \* "model" (about to call the model), "tool" (running the tool
            \* the model asked for) or "done"
    reply   \* the model's last reply; "none" before the first call

vars == << phase, reply >>

TypeOK ==
    /\ phase \in {"model", "tool", "done"}
    /\ reply \in Replies \cup {"none"}

Init ==
    /\ phase = "model"
    /\ reply = "none"

\* The oracle. The model may return any reply; the spec does not choose.
CallModel ==
    /\ phase = "model"
    /\ \E r \in Replies :
          /\ reply' = r
          /\ phase' = IF r = "answer" THEN "done" ELSE "tool"

RunTool ==
    /\ phase = "tool"
    /\ phase' = "model"
    /\ UNCHANGED reply

\* After the answer nothing else happens. Stopping is the design, so the spec
\* says so here instead of turning deadlock checking off.
Halt ==
    /\ phase = "done"
    /\ UNCHANGED vars

Next ==
    \/ CallModel
    \/ RunTool
    \/ Halt

Spec == Init /\ [][Next]_vars

\* Weak fairness on the whole loop: if some step stays possible, a step happens.
FairSpec == Spec /\ WF_vars(Next)

\* The part of CallModel in which the model answers, and two assumptions
\* about the oracle built on it, one weak and one strong.
ModelAnswers ==
    /\ CallModel
    /\ reply' = "answer"

WeakOracleSpec == FairSpec /\ WF_vars(ModelAnswers)
OracleSpec == FairSpec /\ SF_vars(ModelAnswers)

\* Not an assumption about the oracle: the requirement itself, assumed.
\* TLC accepts it, and every check of EventuallyDone then passes.
AssumedSpec == FairSpec /\ <>(phase = "done")

\* The requirement: the loop eventually stops.
EventuallyDone == <>(phase = "done")

\* Witnesses: the loop really answers, and really uses its tool.
Answered == phase = "done"
ToolUsed == reply = "tool"
=============================================================================
