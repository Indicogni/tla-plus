\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCPrintJob -----------------------------
(* The course's own check of the Finished you write, on two jammed
   printers. Each stops in the middle of the job: a real deadlock. With
   your Finished in Next, TLC must still report both.

   The first finishes the first page, starts the second, and never
   finishes it: it jams with the head printing. The second finishes every
   page but the last and never starts that one: it jams with the head idle
   and one page still owed. A Finished that lets the printer rest whenever
   the head is idle, or once all but one page are out, would hide the
   second jam.

   Leave this file as it is. *)
EXTENDS PrintJob

JamEndPage ==
    /\ EndPage
    /\ printed = 0

JamNext ==
    \/ StartPage
    \/ JamEndPage
    \/ Finished

JamSpec == Init /\ [][JamNext]_vars /\ WF_vars(JamNext)

\* The last page is never started.
IdleJamStart ==
    /\ StartPage
    /\ printed < Pages - 1

IdleJamNext ==
    \/ IdleJamStart
    \/ EndPage
    \/ Finished

IdleJamSpec == Init /\ [][IdleJamNext]_vars /\ WF_vars(IdleJamNext)
=============================================================================
