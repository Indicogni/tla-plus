\* SPDX-License-Identifier: MIT
\* Copyright (c) 2026 Indicogni LLC
----------------------------- MODULE MCTaskBoard -----------------------------
(* The course's own check of your OwnerSticks. It lets a worker pick only
   while no other worker stands between its pick and its claim, so no claim
   can land on a task that already has a name. Names still get written, so
   the board does change; they just never get overwritten. OwnerSticks must
   hold here. Leave this file as it is. *)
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
