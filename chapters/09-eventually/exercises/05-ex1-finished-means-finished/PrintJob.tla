\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
------------------------------ MODULE PrintJob ------------------------------
(* A printer working through one job of Pages pages: it starts a page, then
   finishes it, until every page is out. Then the job is over and nothing
   else happens. It abstracts away paper, ink, the queue and time. *)
EXTENDS Naturals

CONSTANT Pages  \* pages in the job; the cfg uses 3

VARIABLES
    printed,    \* pages finished so far
    head        \* "idle" or "printing"

vars == << printed, head >>

TypeOK ==
    /\ printed \in 0..Pages
    /\ head \in {"idle", "printing"}

Init ==
    /\ printed = 0
    /\ head = "idle"

StartPage ==
    /\ head = "idle"
    /\ printed < Pages
    /\ head' = "printing"
    /\ UNCHANGED printed

EndPage ==
    /\ head = "printing"
    /\ printed' = printed + 1
    /\ head' = "idle"

\* The whole job is out.
JobDone == printed = Pages /\ head = "idle"

\* >>> GAP g1 (warm-up): the printer may rest, but only once the whole job is out.
Finished == FALSE                            \* GAP
\* <<< GAP g1

Next ==
    \/ StartPage
    \/ EndPage
    \/ Finished

Spec == Init /\ [][Next]_vars /\ WF_vars(Next)

\* Liveness: the job gets printed.
EventuallyDone == <>JobDone
=============================================================================
