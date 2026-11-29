\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
--------------------------- MODULE MCJobQueueSplit ---------------------------
(* The course's own check of your NoJobTwice. It runs your workers against
   the older library, whose pop_head() read the head and then removed it in
   two calls. Two workers can then read the same head, so one job runs
   twice. Your NoJobTwice must report that. Leave this file as it is. *)
EXTENDS JobQueue

\* The old pop, part 1: read the head, but leave it in the queue. The label
\* "remove" exists only in this check.
ReadHead(w) ==
    /\ pc[w] = "take"
    /\ queue # << >>
    /\ job' = [job EXCEPT ![w] = Head(queue)]
    /\ pc' = [pc EXCEPT ![w] = "remove"]
    /\ UNCHANGED << queue, runs >>

\* The old pop, part 2: remove whatever is at the head now, if anything.
RemoveHead(w) ==
    /\ pc[w] = "remove"
    /\ queue' = IF queue = << >> THEN queue ELSE Tail(queue)
    /\ pc' = [pc EXCEPT ![w] = "run"]
    /\ UNCHANGED << job, runs >>

SplitNext ==
    \/ \E w \in Workers :
        \/ ReadHead(w)
        \/ RemoveHead(w)
        \/ Quit(w)
        \/ Run(w)
    \/ Finished

SplitSpec == Init /\ [][SplitNext]_vars
=============================================================================
