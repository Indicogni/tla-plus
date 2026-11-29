\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCTaskBoard -----------------------------
(* The course's own check of your Pick. It lets a worker pick only while no
   other worker stands between its pick and its claim, so nobody can claim a
   task behind another worker's back. With that rule, a Pick that chooses
   only tasks nobody owns never breaks ClaimsHold, and the board is cleared.
   Leave this file as it is. *)
EXTENDS TaskBoard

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
