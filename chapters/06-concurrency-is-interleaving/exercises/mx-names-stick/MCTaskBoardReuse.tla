\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCTaskBoardReuse ---------------------------
(* The course's own check of your OwnerSticks, from the other side. Here the
   board hands out a finished task again: a worker may pick a task whose
   owner is no longer working on it, and its claim writes a new name over
   the old one. Only one worker picks at a time, so nobody ever works on a
   task that carries someone else's name: ClaimsHold holds. Names do not
   stick, so your OwnerSticks must report a violation. Leave this file as
   it is. *)
EXTENDS TaskBoard

\* A pick that may also take a finished task: one with no owner, or one
\* whose owner is not working on it any more.
RePick(w) ==
    /\ pc[w] = "pick"
    /\ \A q \in Workers : pc[q] # "claim"
    /\ \E t \in Tasks :
        /\ \/ owner[t] = None
           \/ \A q \in Workers : ~(pc[q] = "work" /\ mine[q] = t)
        /\ mine' = [mine EXCEPT ![w] = t]
    /\ pc' = [pc EXCEPT ![w] = "claim"]
    /\ UNCHANGED owner

ReuseNext ==
    \/ \E w \in Workers :
        \/ RePick(w)
        \/ GiveUp(w)
        \/ Claim(w)
        \/ Finish(w)
    \/ Finished

ReuseSpec == Init /\ [][ReuseNext]_vars
=============================================================================
