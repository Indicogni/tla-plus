\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE HelpDesk ------------------------------
(* A customer asks a help desk up to Max questions; the desk answers them.
   Only the counts are modelled: how many questions have been asked, and how
   many answered. It abstracts away what the questions are, who answers, and
   how long anyone waits. *)
EXTENDS Naturals

CONSTANT Max    \* questions in one session; the cfg uses 2, so a second
                \* question can be asked before the first is answered

VARIABLES
    asked,      \* questions asked so far
    answered    \* answers given so far

vars == << asked, answered >>

TypeOK ==
    /\ asked \in 0..Max
    /\ answered \in 0..Max

Init ==
    /\ asked = 0
    /\ answered = 0

Ask ==
    /\ asked < Max
    /\ asked' = asked + 1
    /\ UNCHANGED answered

Answer ==
    /\ answered < asked
    /\ answered' = answered + 1
    /\ UNCHANGED asked

\* The session is over: every question asked and answered. The desk rests.
Finished ==
    /\ answered = Max
    /\ UNCHANGED vars

Next ==
    \/ Ask
    \/ Answer
    \/ Finished

Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

\* The requirement, in the desk manager's words: "every question gets an
\* answer, and nobody gets an answer to a question they did not ask."

\* >>> GAP g1 (core): the safety half. No answer is ever given to a question that was not asked.
NoAnswerUnasked == answered <= asked
\* <<< GAP g1

\* >>> GAP g2 (core): the liveness half. Every question asked is answered, sooner or later.
EveryQuestionAnswered == \A k \in 1..Max : (asked >= k) ~> (answered >= k)
\* <<< GAP g2

\* Witness: two questions are waiting at once.
TwoWaiting == asked - answered = 2
=============================================================================
