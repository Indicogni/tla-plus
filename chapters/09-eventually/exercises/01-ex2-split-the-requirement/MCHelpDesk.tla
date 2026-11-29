\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCHelpDesk -----------------------------
(* The course's own check of the two halves you write in HelpDesk.tla. It
   runs five desks. The eager desk answers the first question before anyone
   has asked it, then behaves; your safety half must fail there. The lazy
   desk is HelpDesk with no fairness: it may stop answering, so your
   liveness half must fail there. The one-answer desk answers the first
   question and may then leave the second unanswered for good; your
   liveness half must fail there too, so it has to cover every question,
   not only the first. On the quiet desk the customer may stop asking at
   any point, but every question that is asked gets its answer; your
   liveness half must pass there, so it must not demand that every
   question be asked. The batch desk answers only once all Max questions
   are in, and the customer may stop after one; your liveness half must
   fail there, so it has to cover a question even when no other follows.
   Leave this file as it is. *)
EXTENDS HelpDesk

\* One answer before any question, and only that one.
EagerAnswer ==
    /\ asked = 0
    /\ answered = 0
    /\ answered' = 1
    /\ UNCHANGED asked

EagerNext ==
    \/ Ask
    \/ Answer
    \/ EagerAnswer
    \/ Finished

EagerSpec == Init /\ [][EagerNext]_vars /\ WF_vars(EagerNext)

LazySpec == Init /\ [][Next]_vars

\* The desk is reliable about the first answer only.
FirstAnswer ==
    /\ Answer
    /\ answered = 0

OneAnswerSpec == Init /\ [][Next]_vars /\ WF_vars(Ask) /\ WF_vars(FirstAnswer)

\* The desk always answers; the customer need not ask.
QuietSpec == Init /\ [][Next]_vars /\ WF_vars(Answer)

\* The desk answers only once every question is in; the customer need not
\* ask them all.
BatchAnswer ==
    /\ Answer
    /\ asked = Max

BatchSpec == Init /\ [][Next]_vars /\ WF_vars(BatchAnswer)
=============================================================================
