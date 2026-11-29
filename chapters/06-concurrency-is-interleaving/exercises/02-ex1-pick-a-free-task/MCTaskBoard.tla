\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCTaskBoard -----------------------------
(* The course's own check of your Pick. It lets a worker pick only while no
   other worker stands between its pick and its claim, so nobody can claim a
   task behind another worker's back. With that rule, a Pick that chooses
   only tasks nobody owns never breaks ClaimsHold, and the board is cleared.
   The two FirstPick witnesses check that the first pick can be either task:
   a Pick that follows a fixed rule, such as CHOOSE, reaches only one of
   them. Leave this file as it is. *)
EXTENDS TaskBoard

CONSTANTS T1, T2  \* the cfg names the two tasks again, to state the witnesses

\* Witnesses: with the board still empty, a worker has picked T1; and, in
\* another run, T2.
FirstPickT1 ==
    \E w \in Workers : pc[w] = "claim" /\ mine[w] = T1 /\ \A t \in Tasks : owner[t] = None
FirstPickT2 ==
    \E w \in Workers : pc[w] = "claim" /\ mine[w] = T2 /\ \A t \in Tasks : owner[t] = None

OnePick(w) ==
    /\ \A q \in Workers : pc[q] # "claim"
    /\ Pick(w)

OnePickNext ==
    \/ \E w \in Workers :
        \/ OnePick(w)
        \/ GiveUp(w)
        \/ Claim(w)
        \/ Finish(w)
    \/ Finished

OnePickSpec == Init /\ [][OnePickNext]_vars
=============================================================================
