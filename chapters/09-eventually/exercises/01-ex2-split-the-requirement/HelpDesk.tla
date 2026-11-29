\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE HelpDesk ------------------------------
(* A customer asks a help desk up to Max questions; the desk answers them.
   Only the counts are modelled: how many questions have been asked, and how
   many answered. It abstracts away what the questions are, who answers, and
   how long anyone waits. *)
EXTENDS Naturals

CONSTANT Max    \* questions in one session; the real desk's cfgs use 2,
                \* so a second question can be asked before the first
                \* is answered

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
NoAnswerUnasked == TRUE                      \* GAP
\* <<< GAP g1

\* The liveness half, written for you. Read ~> as "leads to": once k
\* questions have been asked, k answers follow, sooner or later, for every k.
\* Lesson 09-02 takes the operator apart; for now, ask which kind of property
\* this is, not how to write it.
EveryQuestionAnswered == \A k \in 1..Max : (asked >= k) ~> (answered >= k)

\* A product owner offers a version of the liveness half that TLC could check
\* as an invariant: "every question is answered before the customer asks the
\* next one."

\* >>> GAP g2 (core): the deadline version. A question is answered before the customer asks the next one.
AnsweredBeforeNext == TRUE                   \* GAP
\* <<< GAP g2

\* Witness: two questions are waiting at once.
TwoWaiting == asked - answered = 2
=============================================================================
