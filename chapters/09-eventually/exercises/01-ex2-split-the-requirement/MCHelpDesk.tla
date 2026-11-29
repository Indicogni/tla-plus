\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCHelpDesk -----------------------------
(* The course's own check of the two formulas you write in HelpDesk.tla. It
   runs three broken desks. The echo desk answers the first question twice,
   so the second answer goes to a question nobody asked; your safety half
   must fail there. On the silent desk the customer waits for each answer
   before asking again, so no question is ever still open when the next
   one is asked, but the desk may stop answering for good; both of your
   formulas must hold there, and only the liveness half may fail. On the
   impatient desk, with three questions, the customer waits for the first
   answer only and then asks freely, so the third question is asked while
   the second is still open; your deadline must fail there.
   Leave this file as it is. *)
EXTENDS HelpDesk

\* A second answer to the first question, which nobody asked for.
EchoAnswer ==
    /\ asked = 1
    /\ answered = 1
    /\ answered' = 2
    /\ UNCHANGED asked

EchoNext ==
    \/ Ask
    \/ Answer
    \/ EchoAnswer
    \/ Finished

EchoSpec == Init /\ [][EchoNext]_vars /\ WF_vars(EchoNext)

\* The customer asks only when every earlier question has its answer.
PoliteAsk ==
    /\ answered = asked
    /\ Ask

SilentNext ==
    \/ PoliteAsk
    \/ Answer
    \/ Finished

\* The customer keeps asking while it can; nothing makes the desk answer.
SilentSpec == Init /\ [][SilentNext]_vars /\ WF_vars(PoliteAsk)

\* The customer waits for the first answer, and after that asks freely.
ImpatientAsk ==
    /\ (asked = 1 => answered = 1)
    /\ Ask

ImpatientNext ==
    \/ ImpatientAsk
    \/ Answer
    \/ Finished

ImpatientSpec == Init /\ [][ImpatientNext]_vars /\ WF_vars(ImpatientNext)
=============================================================================
